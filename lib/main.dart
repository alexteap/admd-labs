import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'models/user.dart';
import 'models/bank_account.dart';
import 'models/book.dart';
import 'models/magazine.dart';
import 'models/library.dart';
import 'screens/todo_screen.dart';
import 'todos/bloc/todo_bloc.dart';
import 'todos/bloc/todo_event.dart';
import 'todos/todo_repository.dart';

void main() {
  final dio = Dio(BaseOptions(baseUrl: 'https://jsonplaceholder.typicode.com'));
  final repo = TodoRepository(dio);

  runApp(
    BlocProvider<TodoBloc>(
      create: (_) => TodoBloc(repo)..add(LoadTodos()),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'ADMD - Labs 1-5'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text(widget.title),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.person), text: 'Task I: Users'),
              Tab(icon: Icon(Icons.account_balance), text: 'Task II: Banks'),
              Tab(icon: Icon(Icons.library_books), text: 'Task III: Library'),
              Tab(icon: Icon(Icons.checklist), text: 'Lab 5: Todo Bloc'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            TaskOneView(),
            TaskTwoView(),
            TaskThreeView(),
            TodoScreen(),
          ],
        ),
      ),
    );
  }
}

class TaskOneView extends StatelessWidget {
  const TaskOneView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<User> users = [
      User(name: "Ana Popescu", age: 25, email: "ana@email.com"),
      User(name: "Mihai Ionescu", age: 30),
      User(name: "Elena Radu"),
    ];

    return ListView.builder(
      itemCount: users.length,
      itemBuilder: (context, i) {
        final user = users[i];
        return ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(user.name),
          subtitle: Text(user.email ?? 'Not provided'),
          trailing: Text(user.getDisplayAge()),
        );
      },
    );
  }
}

class TaskTwoView extends StatelessWidget {
  const TaskTwoView({super.key});

  @override
  Widget build(BuildContext context) {
    final acc1 = BankAccount(
      holderName: "Ana Popescu",
      bankBranch: "București Centru",
    );
    acc1.initializeAccount("RO123456789");

    final acc2 = BankAccount(holderName: "Mihai Ionescu", balance: 150.0);
    acc2.initializeAccount("RO987654321");

    final acc3 = BankAccount(holderName: "Elena Radu", balance: 50.0);

    final List<BankAccount> accounts = [acc1, acc2, acc3];

    return ListView.builder(
      itemCount: accounts.length,
      itemBuilder: (context, i) {
        final a = accounts[i];
        String accNumberText = a.isAccountNumberSet()
            ? a.accountNumber
            : "Cont neinițializat!";

        return ListTile(
          leading: const Icon(Icons.account_balance_wallet_outlined),
          title: Text(a.holderName),
          subtitle: Text(
            'Sucursala: ${a.bankBranch ?? "N/A"}\nIBAN: $accNumberText',
          ),
          trailing: Text('${a.balance} RON'),
          isThreeLine: true,
        );
      },
    );
  }
}

class TaskThreeView extends StatelessWidget {
  const TaskThreeView({super.key});

  @override
  Widget build(BuildContext context) {
    final library = Library();
    final student = User(name: "Petrescu Alexandra-Maria", age: 21);
    final altUser = User(name: "Mihai");

    final rustBook = Book(
      title: "Embedded Rust",
      author: "C.B.",
      pageCount: 300,
    );
    final techMag = Magazine(title: "Tech Today", issueNumber: 42);

    library.addItem(rustBook);
    library.addItem(techMag);

    library.borrowItem(
      rustBook,
      student,
      DateTime.now().add(const Duration(days: 14)),
    );
    library.borrowItem(rustBook, altUser, DateTime.now());

    final items = library.allItems;

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        final isBorrowed = item.borrower != null;

        return ListTile(
          leading: Icon(item is Book ? Icons.book : Icons.menu_book_outlined),
          title: Text(item.title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.author ?? 'Autor necunoscut'),
              const SizedBox(height: 4),
              isBorrowed
                  ? Text(
                      'Împrumutat de ${item.borrower!.name}',
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : const Text(
                      'Disponibil',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }
}
