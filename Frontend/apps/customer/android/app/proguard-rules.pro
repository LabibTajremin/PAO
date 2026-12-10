# ML Kit's text recognition plugin references the Chinese, Devanagari, Japanese and
# Korean models; PAO ships only the Latin one, so R8 must not fail on the others.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
