import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class SecondPage extends StatefulWidget {
  final List<Map<String, dynamic>> favorites;

  SecondPage({required this.favorites});

  @override
  _SecondPageState createState() => _SecondPageState();
}

class _SecondPageState extends State<SecondPage> {

  Map<String, List<String>> categories = {
    "Success": [
      "Success is not final!",
      "Work hard in silence!",
    ],
    "Life": [
      "Life is beautiful 🌸",
      "Enjoy every moment!",
    ],
    "Study": [
      "Study hard 📚",
      "Practice makes perfect!",
    ]
  };

  String selectedCategory = "Success";

  // ✅ DELETE FROM SUPABASE
  void deleteFavorite(int index) async {
    final id = widget.favorites[index]['id'];

    await supabase.from('app').delete().eq('id', id);

    setState(() {
      widget.favorites.removeAt(index);
    });
  }

  // ✅ EDIT + UPDATE SUPABASE
  void editFavorite(int index) {
    TextEditingController controller =
        TextEditingController(text: widget.favorites[index]['quote']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit Favorite"),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            child: Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: Text("Update"),
            onPressed: () async {
              final id = widget.favorites[index]['id'];

              await supabase.from('app').update({
                'quote': controller.text,
              }).eq('id', id);

              setState(() {
                widget.favorites[index]['quote'] = controller.text;
              });

              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Quotes & Categories"),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple, Colors.blue],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            children: [
              DropdownButton<String>(
                value: selectedCategory,
                isExpanded: true,
                items: categories.keys.map((String key) {
                  return DropdownMenuItem(
                    value: key,
                    child: Text(key),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),

              Expanded(
                child: ListView(
                  children: [

                    ...categories[selectedCategory]!.map((quote) {
                      return Card(
                        child: Padding(
                          padding: EdgeInsets.all(10),
                          child: Text(quote),
                        ),
                      );
                    }).toList(),

                    Divider(),
                    Text("❤️ Favorites"),

                    ...widget.favorites.asMap().entries.map((entry) {
                      int index = entry.key;
                      String fav = entry.value['quote'];

                      return Card(
                        child: ListTile(
                          title: Text(fav),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => editFavorite(index),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteFavorite(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}