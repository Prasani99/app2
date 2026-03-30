import 'package:flutter/material.dart';
import 'dart:math';
import 'second.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://iylpdhuiicxwclzdlbpv.supabase.co',
    anonKey: 'sb_publishable_30NdKJ4WKlXUmOFhkObKzg_wPNTU941', // ⚠️ replace with real key
  );

  runApp(MyApp());
}

final supabase = Supabase.instance.client;

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDark = false;

  void toggleTheme() {
    setState(() {
      isDark = !isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDark ? ThemeData.dark() : ThemeData.light(),
      home: HomePage(toggleTheme: toggleTheme, isDark: isDark),
    );
  }
}

class HomePage extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDark;

  HomePage({required this.toggleTheme, required this.isDark});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> quotes = [
    "Believe in yourself 💪",
    "Never give up 🔥",
    "Stay positive 😊",
    "Dream big 🌟",
    "Success is coming 🚀"
  ];

  // ✅ IMPORTANT CHANGE
  List<Map<String, dynamic>> favorites = [];

  String currentQuote = "";
  final AudioPlayer player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    generateQuote();
  }

  void generateQuote() {
    final random = Random();
    setState(() {
      currentQuote = quotes[random.nextInt(quotes.length)];
    });
  }

  // ✅ ADD TO SUPABASE
  Future<void> addFavorite() async {
    if (!favorites.any((item) => item['quote'] == currentQuote)) {
      try {
        final response = await supabase
            .from('app')
            .insert({'quote': currentQuote})
            .select();

        final data = response[0];

        setState(() {
          favorites.add(data);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Saved to Supabase ✅")),
        );
      } catch (e) {
        print("ERROR: $e");
      }
    }
  }

  void playMusic() async {
    await player.play(AssetSource('music.mp3'));
  }

  void stopMusic() async {
    await player.stop();
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Motivation App"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.dark_mode),
            onPressed: widget.toggleTheme,
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
                "https://images.unsplash.com/photo-1506744038136-46273834b3fb"),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          color: widget.isDark
              ? Colors.black.withOpacity(0.5)
              : Colors.black.withOpacity(0.3),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Card(
                    elevation: 8,
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        currentQuote,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                  SizedBox(height: 25),

                  ElevatedButton(
                    onPressed: generateQuote,
                    child: Text("🔄 New Quote"),
                  ),

                  SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: addFavorite,
                    child: Text("❤️ Add to Favorite"),
                  ),

                  SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: playMusic,
                    child: Text("▶️ Play Music"),
                  ),

                  SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: stopMusic,
                    child: Text("⏹ Stop Music"),
                  ),

                  SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              SecondPage(favorites: favorites),
                        ),
                      );
                    },
                    child: Text("➡️ More Quotes"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}