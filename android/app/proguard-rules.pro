# Keep MLKit classes
-keep class com.google.mlkit.vision.** { *; }
-keep class com.google.android.gms.vision.** { *; }

# Keep google mlkit text recognition classes and their dependencies
-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.mlkit.vision.text.chinese.** { *; }
-keep class com.google.mlkit.vision.text.devanagari.** { *; }
-keep class com.google.mlkit.vision.text.japanese.** { *; }
-keep class com.google.mlkit.vision.text.korean.** { *; }
-keep class com.google.mlkit.vision.text.internal.** { *; }
-keep class com.google.mlkit.vision.text.custom.** { *; }

# Keep constructors and builders
-keepclassmembers class * {
    @com.google.mlkit.common.annotation.UsedByReflection *;
}

# Keep share_plus classes
-keep class dev.fluttercommunity.plus.share.** { *; }
-keep class androidx.core.content.FileProvider { *; }
-keepclassmembers class * extends androidx.core.content.FileProvider { *; }

# Keep all native methods and their classes
-keepclasseswithmembers,includedescriptorclasses class * {
    native <methods>;
}

# Keep MLKit options and modules
-keep class com.google.android.gms.tasks.** { *; }
-keep class com.google.android.gms.common.** { *; }
-keep class com.google.android.gms.internal.** { *; }