"""Serve a Flutter web build and verify it in a local Chrome session."""

import argparse
import asyncio
from contextlib import suppress
from email.utils import formatdate
import os
from pathlib import Path
import time

# Windows asyncio sendfile can stall when Chrome closes and pools connections.
if os.name == 'nt':
    os.environ.setdefault('AIOHTTP_NOSENDFILE', '1')

from aiohttp import WSMsgType, web
from playwright.async_api import async_playwright


async def websocket_echo(request):
    socket = web.WebSocketResponse()
    await socket.prepare(request)
    async for message in socket:
        if message.type == WSMsgType.TEXT:
            await socket.send_str(message.data)
        elif message.type == WSMsgType.BINARY:
            await socket.send_bytes(message.data)
    return socket


async def check(build, chrome, wasm):
    if not (build / 'index.html').is_file():
        raise ValueError(f'No Flutter web build at {build}')

    async def index(_):
        return web.FileResponse(build / 'index.html')

    async def json_response(_):
        return web.json_response({'message': 'browser OK'})

    async def empty_response(_):
        return web.Response(status=204)

    async def retry_response(_):
        return web.Response(
            status=503,
            text='Retry later',
            headers={'Retry-After': formatdate(time.time() + 60, usegmt=True)},
        )

    async def slow_response(_):
        await asyncio.sleep(2)
        return web.Response(text='This response should time out')

    async def browser_headers(_, response):
        response.headers['Cross-Origin-Opener-Policy'] = 'same-origin'
        response.headers['Cross-Origin-Embedder-Policy'] = 'require-corp'

    app = web.Application()
    app.on_response_prepare.append(browser_headers)
    app.router.add_get('/', index)
    app.router.add_get('/smoke-json', json_response)
    app.router.add_get('/smoke-empty', empty_response)
    app.router.add_get('/smoke-retry', retry_response)
    app.router.add_get('/smoke-slow', slow_response)
    app.router.add_get('/smoke-ws', websocket_echo)
    app.router.add_static('/', build)
    runner = web.AppRunner(app, shutdown_timeout=5)
    await runner.setup()
    try:
        await web.TCPSite(runner, '127.0.0.1', 0).start()
        port = runner.addresses[0][1]
        print(f'Opening http://127.0.0.1:{port}/ in Chrome', flush=True)
        async with async_playwright() as playwright:
            browser = await playwright.chromium.launch(
                channel=None if chrome else 'chrome', executable_path=chrome
            )
            page = await browser.new_page(service_workers='block')
            page.set_default_timeout(5000)
            errors = []
            console_errors = []
            request_failures = []
            page.on('pageerror', lambda error: errors.append(error.stack or str(error)))
            page.on(
                'console',
                lambda message: console_errors.append(message.text)
                if message.type == 'error' else None,
            )
            page.on('requestfailed', lambda req: request_failures.append((req.url, req.failure)))
            main = 'main.dart.wasm' if wasm else 'main.dart.js'
            try:
                async with page.expect_response(
                    lambda response: response.ok and response.url.endswith('/' + main),
                    timeout=30000,
                ):
                    await page.goto(f'http://127.0.0.1:{port}/', wait_until='domcontentloaded')
                print(f'Chrome loaded {main}', flush=True)

                def button(label):
                    return page.get_by_role('button', name=label, exact=True)

                async def check_text(text, present=True, timeout=5):
                    deadline = time.monotonic() + timeout
                    while time.monotonic() < deadline:
                        snapshot = await page.locator('body').aria_snapshot()
                        if (text in snapshot) == present:
                            return
                        await asyncio.sleep(0.05)
                    raise AssertionError(f'Expected {text!r} to be present: {present}')

                await check_text('isWeb: true')
                await button('increment').click()
                await check_text('obs 1')
                await check_text('status: saved:1')
                await button('toggle theme').click()
                await check_text('mode: dark')
                await button('open second').click()
                await check_text('second 1')
                print('Opened second route', flush=True)
                await button('go back').click()
                await check_text('mode: dark')
                await button('dialog').click()
                await check_text('smoke dialog')
                await button('close dialog').click()
                await check_text('smoke dialog', present=False)
                await button('snackbar').click()
                await check_text('web smoke')
                await check_text('web smoke', present=False, timeout=8)
                await button('check transport').click()
                await check_text('transport: passed', timeout=12)
                if errors:
                    raise AssertionError(f'Unhandled browser errors: {errors}')
                print(f'PASS: {main}, platform, state, routing, overlays, HTTP and WebSocket')
            except Exception as error:
                print(f'Check failed: {error}', flush=True)
                print(f'Unhandled browser errors: {errors}')
                print(f'Browser console errors: {console_errors}')
                print(f'Failed browser requests: {request_failures}')
                with suppress(Exception):
                    print(await page.locator('body').aria_snapshot(timeout=1000))
                raise
            finally:
                await browser.close()
    finally:
        await runner.cleanup()


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('build', type=Path)
    parser.add_argument('--chrome', help='Path to the Chrome executable')
    parser.add_argument('--wasm', action='store_true')
    args = parser.parse_args()
    asyncio.run(check(args.build.resolve(), args.chrome, args.wasm))
