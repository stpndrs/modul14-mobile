import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mod14_103082430002/custom_location.dart';
import 'package:mod14_103082430002/map_page.dart';

class ListPage extends StatefulWidget {
  const ListPage({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  List<CustomLocation> savedLocations = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: savedLocations.isEmpty ? Center(child: Text("Belum ada alamt")) : ListView.builder(itemBuilder: (context, index) {
        final lokasi = savedLocations[index];
        return ListTile(
          title: Text(lokasi.alamat),
          subtitle: Text("Lat : ${lokasi.lat} ; Long : ${lokasi.lng}"),
        );
      }),

      floatingActionButton: FloatingActionButton(onPressed: () async {
        final CustomLocation lokasi = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MapPage(savedLocations: savedLocations))
        );

        if (lokasi != null) {
          setState(() {
            savedLocations.add(lokasi);
          });
        }
      }),
    );
  }
}
