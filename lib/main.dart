import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(MyApp());
}

//////////////////////////
// MODEL
//////////////////////////

class Game {
  final int id;
  final String name;
  final String genre;
  final int year;
  final double price;
  final String image;

  Game(this.id, this.name, this.genre, this.year, this.price, this.image);

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      json['id'],
      json['name'],
      json['genre'],
      json['year'],
      json['price'].toDouble(),
      json['image'],
    );
  }
}

//////////////////////////
// FAKE API (JSON)
//////////////////////////

class FakeApi {
  Future<List<Game>> fetchGames() async {
    final jsonString = await rootBundle.loadString('assets/games.json');
    final List data = json.decode(jsonString);
    return data.map((e) => Game.fromJson(e)).toList();
  }
}

//////////////////////////
// BLOC BASE
//////////////////////////

abstract class BlocBase {
  void dispose();
}

//////////////////////////
// BLOC
//////////////////////////

class GamesBloc implements BlocBase {
  final _api = FakeApi();
  final _controller = StreamController<List<Game>>();

  Stream<List<Game>> get stream => _controller.stream;

  GamesBloc() {
    load();
  }

  void load() async {
    final games = await _api.fetchGames();
    _controller.sink.add(games);
  }

  @override
  void dispose() {
    _controller.close();
  }
}

//////////////////////////
// BLOC PROVIDER
//////////////////////////

class BlocProvider<T extends BlocBase> extends InheritedWidget {
  final T bloc;

  const BlocProvider({required this.bloc, required Widget child, Key? key})
      : super(key: key, child: child);

  static T of<T extends BlocBase>(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<BlocProvider<T>>();
    return provider!.bloc;
  }

  @override
  bool updateShouldNotify(_) => false;
}

//////////////////////////
// APP
//////////////////////////

class MyApp extends StatelessWidget {
  final bloc = GamesBloc();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: BlocProvider(
        bloc: bloc,
        child: GamesScreen(),
      ),
    );
  }
}

//////////////////////////
// UI
//////////////////////////

class GamesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<GamesBloc>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Game Store")),
      body: StreamBuilder<List<Game>>(
        stream: bloc.stream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final games = snapshot.data!;

          return ListView.builder(
            itemCount: games.length,
            itemBuilder: (context, i) {
              final g = games[i];

              return ListTile(
                leading: Image.network(g.image, width: 50),
                title: Text(g.name),
                subtitle: Text("${g.genre} ${g.year}"),
                trailing:
                    Text(g.price == 0 ? "FREE" : "\$${g.price}"),
              );
            },
          );
        },
      ),
    );
  }
}