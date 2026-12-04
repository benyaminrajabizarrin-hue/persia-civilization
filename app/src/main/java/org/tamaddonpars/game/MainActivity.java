package org.tamaddonpars.game;
import android.app.Activity;import android.os.Bundle;import android.webkit.WebSettings;import android.webkit.WebView;import android.webkit.WebViewClient;import android.graphics.Color;
public class MainActivity extends Activity {
 private WebView game;
 @Override public void onCreate(Bundle state){super.onCreate(state);getWindow().setStatusBarColor(Color.rgb(10,19,34));getWindow().setNavigationBarColor(Color.rgb(10,19,34));game=new WebView(this);game.setBackgroundColor(Color.rgb(10,19,34));WebSettings s=game.getSettings();s.setJavaScriptEnabled(true);s.setDomStorageEnabled(true);s.setAllowFileAccess(true);s.setAllowContentAccess(false);game.setWebViewClient(new WebViewClient());setContentView(game);game.loadUrl("file:///android_asset/index.html");}
 @Override public void onBackPressed(){if(game!=null&&game.canGoBack())game.goBack();else super.onBackPressed();}
}
