# ML Kit : le paquet de reconnaissance de texte référence les modèles
# chinois, japonais, coréen et devanagari, qu'on n'embarque pas.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# flutter_local_notifications : les rappels programmés sont sérialisés
# avec Gson ; R8 ne doit pas renommer ces classes.
-keep class com.dexterous.** { *; }
-keepattributes Signature
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken