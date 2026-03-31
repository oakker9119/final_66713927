import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:final_66713927/Login.dart';

void main() => runApp(const MyApp());

//////////////////////////////////////////////////////////////
// 🔥 แก้ตรงนี้ให้ตรงกับโฟลเดอร์จริง
//////////////////////////////////////////////////////////////

const String baseUrl = "http://127.0.0.1/final_66713927/php_api/";
const String imageFolder = "images"; // ✅ เปลี่ยนตามโฟลเดอร์คุณ

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: placesList(),
      debugShowCheckedModeBanner: false,
    );
  }
}

//////////////////////////////////////////////////////////////
// LIST PAGE
//////////////////////////////////////////////////////////////

class placesList extends StatefulWidget {
  const placesList({super.key});

  @override
  State<placesList> createState() => _placesListState();
}

class _placesListState extends State<placesList> {
  List places = [];
  List filteredplaces = [];
  bool isLoading = true;

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchplaces();
  }

  ////////////////////////////////////////////////////////////
  // FETCH
  ////////////////////////////////////////////////////////////

  Future<void> fetchplaces() async {
    try {
      final response =
          await http.get(Uri.parse("${baseUrl}show_data.php"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          places = data;
          filteredplaces = data;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Fetch Error: $e");
    }
  }

  ////////////////////////////////////////////////////////////
  // SEARCH
  ////////////////////////////////////////////////////////////

  void filterplaces(String query) {
    setState(() {
      filteredplaces = places.where((item) {
        final name = item['eq_name']?.toLowerCase() ?? '';
        return name.contains(query.toLowerCase());
      }).toList();
    });
  }

  ////////////////////////////////////////////////////////////
  // UI
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('หน้าแรก')),

      ////////////////////////////////////////////////////////
      // DRAWER
      ////////////////////////////////////////////////////////
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.deepPurple),
              accountName: Text("ธนากร โพธิ์อามาตย์"),
              accountEmail: Text("66713927"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.deepPurple),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("หน้าแรก"),
              onTap: () => Navigator.pop(context),
            ),

            ListTile(
              leading: const Icon(Icons.login),
              title: const Text("เข้าสู่ระบบ"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
            ),
          ],
        ),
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
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                labelText: 'ค้นหาอุปกรณ์',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: filterplaces,
            ),
          ),

          ////////////////////////////////////////////////////
          // LIST
          ////////////////////////////////////////////////////
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredplaces.isEmpty
                    ? const Center(child: Text("ไม่มีข้อมูล"))
                    : ListView.builder(
                        itemCount: filteredplaces.length,
                        itemBuilder: (context, index) {
                          final item = filteredplaces[index];

                          String imageUrl =
                              "${baseUrl}${imageFolder}/${item['image']}";

                          return Card(
                            child: ListTile(
                              leading: SizedBox(
                                width: 70,
                                height: 70,
                                child: Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.image_not_supported),
                                ),
                              ),
                              title: Text(item['eq_name'] ?? 'No Name'),
                              subtitle: Text(item['detail'] ?? ''),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        placesDetail(places: item),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////////////////
// DETAIL
//////////////////////////////////////////////////////////////

class placesDetail extends StatelessWidget {
  final dynamic places;

  const placesDetail({super.key, required this.places});

  @override
  Widget build(BuildContext context) {
    String imageUrl =
        "${baseUrl}${imageFolder}/${places['image']}";

    return Scaffold(
      appBar: AppBar(title: Text(places['eq_name'] ?? 'Detail')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Image.network(
              imageUrl,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported),
            ),
            const SizedBox(height: 20),
            Text(
              places['eq_name'] ?? '',
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text('จำนวน: ${places['num']}'),
            Text('รายละเอียด: ${places['detail']}'),
          ],
        ),
      ),
    );
  }
}