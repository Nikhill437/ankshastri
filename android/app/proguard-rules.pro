# WorkManager (used by flutter_downloader for the report "Download" action)
# instantiates its Room-generated database implementation via reflection at
# startup. Without these keep rules, R8 strips/renames that generated class
# in release builds and the app crashes immediately on launch with:
#   java.lang.RuntimeException: Failed to create an instance of class
#   androidx.work.impl.WorkDatabase.canonicalName
-keep class androidx.work.** { *; }
-keep class androidx.room.** { *; }
-dontwarn androidx.work.**
