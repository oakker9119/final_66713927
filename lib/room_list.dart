import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// ✅ สำคัญมาก (เพิ่มบรรทัดนี้)
import 'add_page.dart';

//////////////////////////////////////////////////////////////
// CONFIG
//////////////////////////////////////////////////////////////

const String baseUrl = "http://127.0.0.1/final_66713927/php_api/";

//////////////////////////////////////////////////////////////
// MAIN PAGE
//////////////////////////////////////////////////////////////

class EquipmentListPage extends StatefulWidget {
  const EquipmentListPage({super.key});

  @override
  State<EquipmentListPage> createState() => _EquipmentListPageState();
}

class _EquipmentListPageState extends State<EquipmentListPage> {
  List items = [];
  List filtered = [];

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  ////////////////////////////////////////////////////////////
  // FETCH DATA
  ////////////////////////////////////////////////////////////

  Future fetchData() async {
    final res = await http.get(Uri.parse("${baseUrl}show_data.php"));

    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      setState(() {
        items = data;
        filtered = data;
      });
    }
  }

  ////////////////////////////////////////////////////////////
  // SEARCH
  ////////////////////////////////////////////////////////////

  void search(String q) {
    setState(() {
      filtered = items.where((e) {
        final name = e['eq_name'].toLowerCase();
        return name.contains(q.toLowerCase());
      }).toList();
    });
  }

  ////////////////////////////////////////////////////////////
  // DELETE
  ////////////////////////////////////////////////////////////

  Future deleteItem(id) async {
    await http.get(Uri.parse("${baseUrl}delete.php?id=$id"));
    fetchData();
  }

  ////////////////////////////////////////////////////////////
  // UI
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      ////////////////////////////////////////////////////////
      // APP BAR
      ////////////////////////////////////////////////////////
      appBar: AppBar(
        title: const Text("Equipment List"),
        actions: const [
          Padding(
            padding: EdgeInsets.all(10),
            child: Center(child: Text("Welcome, ธนากร โพธิ์อามาตย์")),
          )
        ],
      ),

      ////////////////////////////////////////////////////////
      // BODY
      ////////////////////////////////////////////////////////
      body: Column(
        children: [
          ////////////////////////////////////////////////////
          // SEARCH
          ////////////////////////////////////////////////////
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: "Search equipment",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: search,
            ),
          ),

          ////////////////////////////////////////////////////
          // LIST
          ////////////////////////////////////////////////////
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final item = filtered[index];

                String img =
                    "${baseUrl}images/${item['image']}";

                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: Image.network(
                      img,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image_not_supported),
                    ),
                    title: Text(
                      item['eq_name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(item['detail'] ?? ""),

                    //////////////////////////////////////////////////
                    // MENU
                    //////////////////////////////////////////////////
                    trailing: PopupMenuButton(
                      onSelected: (v) {
                        if (v == 'delete') {
                          deleteItem(item['id']);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('แก้ไข')),
                        PopupMenuItem(value: 'delete', child: Text('ลบ')),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      ////////////////////////////////////////////////////////
      // ✅ ปุ่ม + (แก้แล้ว)
      ////////////////////////////////////////////////////////
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddplacesPage(),
            ),
          );

          // รีโหลดหลังเพิ่ม
          if (result == true) {
            fetchData();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}