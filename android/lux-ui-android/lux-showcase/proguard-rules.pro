# Lux UI Android — Release R8 rules.
#
# The whole UI stack is pure Jetpack Compose Foundation + UI (no Google Material
# design-system dependency, no icon library), so only host-side rules are needed.

-dontwarn org.jetbrains.annotations.**
-dontwarn kotlin.**
-dontwarn kotlinx.**
-dontwarn org.intellij.lang.annotations.**

# Keep the launcher entry point reachable by name.
-keep class com.lux.ui.showcase.LuxShowcaseActivity { *; }
