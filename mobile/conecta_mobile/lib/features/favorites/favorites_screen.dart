import 'package:flutter/material.dart';
import '../../data/api_client.dart';
class FavoritesScreen extends StatefulWidget {
 const FavoritesScreen({super.key, required this.api});
 final ApiClient api;
 @override State<FavoritesScreen> createState()=>_FavoritesScreenState();
}
class _FavoritesScreenState extends State<FavoritesScreen> {
 late Future<List<Map<String,dynamic>>> items;
 @override void initState(){super.initState();items=widget.api.favorites();}
 Future<void> remove(String id) async {
  try {await widget.api.removeFavorite(id);if(mounted)setState(()=>items=widget.api.favorites());}
  catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}
 }
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:Text('Favoritos')),
  body:FutureBuilder<List<Map<String,dynamic>>>(future:items,builder:(context,snapshot){
   if(snapshot.hasError)return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Text('${snapshot.error}'),TextButton(onPressed:()=>setState(()=>items=widget.api.favorites()),child:Text('Tentar novamente'))]));
   if(!snapshot.hasData)return Center(child:CircularProgressIndicator());
   if(snapshot.data!.isEmpty)return Center(child:Padding(padding:EdgeInsets.all(24),child:Text('Você ainda não salvou perfis. Encontre pessoas em Explorar e salve nos favoritos.')));
   return ListView(children:snapshot.data!.map((p)=>Card(child:ListTile(title:Text('${p['name']??p['fullName']}'),subtitle:Text('${p['city']}'),trailing:IconButton(tooltip:'Remover dos favoritos',icon:Icon(Icons.bookmark_remove_outlined),onPressed:()=>remove('${p['id']}'))))).toList());
  }));
}
