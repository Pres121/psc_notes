# Flutter Wrapper Keep Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.provider.** { *; }
-keep class io.flutter.plugin.editing.** { *; }
-dontwarn io.flutter.embedding.**

# Keep annotations used by Flutter plugins
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

# Hive storage keep rules
-keep class hive.** { *; }
-keepclassmembers class * extends hive.** { *; }

# PDF / BouncyCastle / HTTP keep rules & ignore warnings
-dontwarn com.tom_roush.pdfbox.**
-dontwarn org.bouncycastle.**
-dontwarn okhttp3.**
-dontwarn javax.annotation.**
