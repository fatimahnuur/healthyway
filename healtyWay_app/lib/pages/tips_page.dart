import 'package:flutter/material.dart';
import 'package:healthyway/pages/favorites_page.dart';


class TipsPage extends StatefulWidget {
  const TipsPage({super.key});

  @override
  State<TipsPage> createState() => _TipsPageState();
}

class _TipsPageState extends State<TipsPage> {
  int selectedCategory = 0;
  Set<int> favorites = {};
  int openedIndex = -1;

  // ===================== MASLAHATLAR (ASSETS RASMLAR BILAN) =====================
  final List<Map<String, dynamic>> tips = [
    {
      "cat": 1,
      "img": "assets/images/water.jpg",
      "title": "Kuniga 6–8 stakan suv iching",
      "text":
      "Suv organizmning eng asosiy tarkibiy qismidir va metabolizm jarayonini tezlashtirishda muhim rol o‘ynaydi. Yetarli miqdorda suv ichish ovqat hazm bo‘lishini yaxshilaydi, toksinlarni chiqarib tashlashga yordam beradi, hujayralar faoliyatini qo‘llab-quvvatlaydi va energiya darajasini oshiradi. Qon aylanishi yaxshi bo‘lishi natijasida organlar kislorod bilan to‘liq ta’minlanadi, bu esa umumiy sog‘liqni mustahkamlaydi. Suv terini namlab, elastikligini saqlaydi, quruqlik, toshmalar va erta qarishning oldini oladi. Kun davomida har 1–2 soatda bir stakan ichish tanaga foyda beradi."
    },
    {
      "cat": 2,
      "img": "assets/images/vegs.jpg",
      "title": "Sabzavot va meva ko‘proq iste'mol qiling",
      "text":
      "Kuniga kamida 400g sabzavot va mevalar iste'mol qilish immunitetni mustahkamlaydi, hazmni yaxshilaydi, vitamin yetkazib beradi."
    },
    {
      "cat": 2,
      "img": "assets/images/sugar.jpg",
      "title": "Shakar iste'molini kamaytiring",
      "text":
      "Shakar ko‘p iste'moli vazn ortishi va diabet xavfini oshiradi. Uning o‘rniga meva yoki qora shokolad tanlang."
    },
    {
      "cat": 3,
      "img": "assets/images/sleep.jpg",
      "title": "7–8 soat uyqu qiling",
      "text":
      "Uyqu yetishmasligi charchash, kayfiyat buzilishi va bosh og'rig‘iga sabab bo‘ladi. Kechqurun gadjetlardan uzoqlashish foydali."
    },
    {
      "cat": 4,
      "img": "assets/images/walk.jpg",
      "title": "Kuniga 20–30 min piyoda yuring",
      "text":
      "Yurish qon aylanishini yaxshilaydi, kayfiyatni ko'taradi va yurakni mustahkamlaydi. Har kuni odat qiling."
    },
    {
      "cat": 4,
      "img": "assets/images/workout.jpg",
      "title": "Haftasiga 3 marta mashq qiling",
      "text":
      "Jismoniy faollik mushaklarni mustahkamlaydi, yog' yo‘qotadi, immunitetni oshiradi va kayfiyatni yaxshilaydi."
    },
  ];

  @override
  Widget build(BuildContext context) {
    List filtered = selectedCategory == 0 ?
    tips : tips.where((e) => e['cat'] == selectedCategory).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8EA),

      appBar: AppBar(
        backgroundColor: Color(0xFF2EA53A),
        centerTitle: true,
        title: const Text("Maslahatlar",
            style: TextStyle(fontSize:22,fontWeight:FontWeight.w800,color: Colors.white)),

        actions: [
          IconButton(
            icon: const Icon(Icons.favorite,color: Colors.redAccent,size:28),
            onPressed: (){
              Navigator.push(context,
                  MaterialPageRoute(builder: (_)=> FavoritesPage(favorites: favorites, tips: tips)));
            },
          )
        ],
      ),

      body: Column(
        children: [

          const SizedBox(height:12),

          _categorySelector(),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final t = filtered[i];
                int index = tips.indexOf(t);
                bool open = openedIndex == index;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom:16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(color: Colors.black12.withOpacity(.07),
                          blurRadius:10,offset: const Offset(0,5))
                    ],
                  ),

                  child: InkWell(
                    onTap: ()=> setState(()=> openedIndex = open ? -1 : index),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(t["img"],
                                height:70,width:70,fit: BoxFit.cover),
                          ),

                          const SizedBox(width:12),

                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t["title"],
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize:17,fontWeight:FontWeight.bold),
                              ),
                            ],
                          )),

                          IconButton(
                            icon: Icon(
                              favorites.contains(index) ? Icons.favorite : Icons.favorite_border,
                              color: favorites.contains(index) ? Colors.red : Colors.black54,
                            ),
                            onPressed: ()=> setState(() {
                              favorites.contains(index)
                                  ? favorites.remove(index)
                                  : favorites.add(index);
                            }),
                          )
                        ]),

                        if(open) const SizedBox(height:10),
                        if(open)
                          Text(t["text"],style: const TextStyle(fontSize:15,height:1.55)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ===================== CATEGORY SELECTOR =====================
  Widget _categorySelector(){
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal:16),
      child: Row(children: [
        _catBtn(0,"Hammasi",Colors.black),
        _catBtn(1,"Suv",Colors.blue),
        _catBtn(2,"Ovqat",Colors.orange),
        _catBtn(3,"Uyqu",Colors.purple),
        _catBtn(4,"Sport",Colors.green),
      ]),
    );
  }

  Widget _catBtn(int id, String text, Color c){
    bool active = (selectedCategory == id);
    return Padding(
      padding: const EdgeInsets.only(right:10),
      child: InkWell(
        onTap: ()=> setState(()=> selectedCategory=id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds:300),
          padding: const EdgeInsets.symmetric(horizontal:18,vertical:10),
          decoration: BoxDecoration(
            color: active ? c : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c,width:2),
          ),
          child: Text(text,
              style: TextStyle(color:active?Colors.white:c,fontWeight:FontWeight.w600,fontSize:14)),
        ),
      ),
    );
  }
}
