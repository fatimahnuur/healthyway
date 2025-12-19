import 'package:flutter/material.dart';

class FavoritesPage extends StatelessWidget {
  final Set<int> favorites;  // TipsPage dan keladi
  final List<Map<String, dynamic>> tips; // Barcha maslahatlar

  const FavoritesPage({
    super.key,
    required this.favorites,
    required this.tips,
  });

  @override
  Widget build(BuildContext context) {
    List favTips = tips.where((tip) => favorites.contains(tips.indexOf(tip))).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8EA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2EA53A),
        title: const Text("Saqlanganlar", style: TextStyle(fontSize: 23,fontWeight: FontWeight.w700,color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: ()=> Navigator.pop(context),
        ),
      ),

      body: favTips.isEmpty
          ? const Center(
        child: Text(
          "Saqlangan maslahatlar yo‘q",
          style: TextStyle(fontSize:18,color: Colors.black54),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: favTips.length,
        itemBuilder: (_, i) {
          final t = favTips[i];

          return Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom:16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow:[
                BoxShadow(
                  color: Colors.black12.withOpacity(.08),
                  blurRadius: 10,
                  offset: const Offset(0,5),
                )
              ],
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        t["img"],
                        height:65,width:65,
                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(width:12),
                    Expanded(
                      child: Text(
                        t["title"],
                        style: const TextStyle(
                            fontSize:17,fontWeight:FontWeight.w700),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height:10),
                Text(
                  t["text"],
                  style: const TextStyle(fontSize:15,height:1.45),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
