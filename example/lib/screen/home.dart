import 'package:example/controller/todos_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get_x_master/get_x_master.dart';

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    final todos = TodosController.to.todos;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(
            floating: true,
            automaticallyImplyLeading: false,
            title: Text('Todos', style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.deepPurple,
          ),
          if (todos.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('No todos')),
            )
          else
            SliverList.builder(
              itemCount: todos.length,
              itemBuilder: (context, index) {
                return Card(child: ListTile(title: Text('Todo $index')));
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.bottomSheetExpandable(
            initialChildSize: 0.5,
            minChildSize: 0.25,
            maxChildSize: 0.75,
            borderRadius: 20.0,
            isDismissible: true,
            enableDrag: true,
            startFromTop: true,
            isShowCloseBottom: true,
            itemPaddingTop: 50,
            builder: (context) {
              return LoginWidget();
            },
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class LoginWidget extends StatelessWidget {
  const LoginWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Get.width,
      height: Get.height,
      //  color: Colors.white,
      child: Column(
        spacing: 15.0,
        children: [
          TextFormField(
            decoration: InputDecoration(
              labelText: "Title",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
            ),
          ),
          TextFormField(
            minLines: 4,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: "Description",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
            ),
          ),
          MaterialButton(
            onPressed: () {
              Navigator.pop(context);
            },
            minWidth: context.width,
            color: Colors.deepPurpleAccent,
            height: 56,
            child: Text("Add", style: TextStyle(color: Colors.white)),
          ),
        ],
      ).paddingAll(15.0),
    );
  }
}
