import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:conecta_mobile/data/api_client.dart';

class LiveTestTokens implements TokenStore {
 String? token;
 @override Future<String?> read() async=>token;
 @override Future<void> write(String value) async {token=value;}
 @override Future<void> clear() async {token=null;}
}

void main(){
 test('Flutter ApiClient consumes the actual isolated Spring/ML API',() async {
  final session=jsonDecode(File('../../tmp/ml-e2e/session.json').readAsStringSync()) as Map<String,dynamic>;
  final api=ApiClient(baseUrl:'http://127.0.0.1:18085/api',tokenStore:LiveTestTokens());
  await api.login(email:session['credentials']['email'] as String,password:session['credentials']['password'] as String);
  final rows=await api.matches();expect(rows,isNotEmpty);
  expect(rows.every((r)=>r['trainingDataOrigin']=='synthetic' && r['validatedOnRealUsers']==false),isTrue);
  for(var i=0;i<rows.length;i++){
   expect(rows[i]['score'],inInclusiveRange(0,1));
   if(i>0)expect(rows[i-1]['score'] as num,greaterThanOrEqualTo(rows[i]['score'] as num));
  }
 },skip:Platform.environment['ML_ISOLATED_TEST']!='true');
}
