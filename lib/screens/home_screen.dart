import 'package:flutter/material.dart';
import 'package:wisata_candi_charoline/data/candi_data.dart';
import 'package:wisata_candi_charoline/models/candi.dart';
import 'package:wisata_candi_charoline/widgets/item_card.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //TODO: 1. Buat AppBar dengan judul Wisata Candi
      appBar: AppBar(title: Text('Wisata Candi'),),
      //TODO: 2. Buat body dengan Gridview.builder
      body: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
          padding: EdgeInsets.all(8),
          itemCount: candiList.length,
          itemBuilder: (context,index) {
            Candi candi = candiList[index];
            //TODO: 3. Buat ItemCard sebagai return value dari Gridview.builder
            return ItemCard(candi: candi);
          }),
    );
  }
}
