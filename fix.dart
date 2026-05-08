import 'dart:io';

void main() {
  final file = File('lib/screens/prescriptor_home_screen.dart');
  var content = file.readAsStringSync(); // defaults to utf8
  
  content = content.replaceAll('Ã©', 'é');
  content = content.replaceAll('Ã¨', 'è');
  content = content.replaceAll('Ãª', 'ê');
  content = content.replaceAll('Ã§', 'ç');
  content = content.replaceAll('Ã¢', 'â');
  content = content.replaceAll('Ã»', 'û');
  content = content.replaceAll('Ã®', 'î');
  content = content.replaceAll('Ã´', 'ô');
  content = content.replaceAll('Ã ', 'à'); // Ã and NBSP
  content = content.replaceAll('Ã¯', 'ï');
  content = content.replaceAll('Â°', '°');
  content = content.replaceAll('â‚¬', '€');
  content = content.replaceAll('â”€', '─');
  content = content.replaceAll('ÃŠ', 'Ê');
  content = content.replaceAll('Â©', '©');
  // Fallback for isolated Ã
  content = content.replaceAll('Ã ', 'à ');
  content = content.replaceAll('Ã-', 'à-');

  file.writeAsStringSync(content);
  print('done');
}
