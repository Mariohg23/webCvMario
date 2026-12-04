import 'package:web/web.dart' as web;

class UrlService{
  static void openUrl(String url){
    web.window.open(url, '_blank');
  }
}