from pathlib import Path
import re

manifest = Path("android/app/src/main/AndroidManifest.xml")
if not manifest.exists():
    raise SystemExit("AndroidManifest.xml introuvable après flutter create")

xml = manifest.read_text(encoding="utf-8")

permissions = [
    '    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />',
    '    <uses-permission android:name="android.permission.VIBRATE" />',
    '    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />',
    '    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />',
]
for permission in permissions:
    name = re.search(r'android:name="([^"]+)"', permission).group(1)
    if name not in xml:
        xml = xml.replace("<application", permission + "\\n    <application", 1)

receivers = """        <receiver
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"
            android:exported="false" />
        <receiver
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"
            android:exported="false">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON" />
            </intent-filter>
        </receiver>
"""
if "ScheduledNotificationReceiver" not in xml:
    xml = xml.replace("</application>", receivers + "    </application>", 1)

manifest.write_text(xml, encoding="utf-8")

# Enable Java API desugaring required by flutter_local_notifications 19.x.
gradle_files = [
    Path("android/app/build.gradle.kts"),
    Path("android/app/build.gradle"),
]
gradle = next((p for p in gradle_files if p.exists()), None)
if gradle is None:
    raise SystemExit("Fichier Gradle Android introuvable")

text = gradle.read_text(encoding="utf-8")
if gradle.suffix == ".kts":
    if "isCoreLibraryDesugaringEnabled" not in text:
        if "compileOptions {" not in text:
            raise SystemExit("Bloc compileOptions introuvable dans build.gradle.kts")
        text = text.replace(
            "compileOptions {",
            "compileOptions {\\n        isCoreLibraryDesugaringEnabled = true",
            1,
        )
    dep = 'coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")'
    if dep not in text:
        match = re.search(r"dependencies\\s*\\{", text)
        if not match:
            text += "\\ndependencies {\\n    " + dep + "\\n}\\n"
        else:
            pos = match.end()
            text = text[:pos] + "\\n    " + dep + text[pos:]
else:
    if "coreLibraryDesugaringEnabled" not in text:
        if "compileOptions {" not in text:
            raise SystemExit("Bloc compileOptions introuvable dans build.gradle")
        text = text.replace(
            "compileOptions {",
            "compileOptions {\\n        coreLibraryDesugaringEnabled true",
            1,
        )
    dep = "coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'"
    if dep not in text:
        match = re.search(r"dependencies\\s*\\{", text)
        if not match:
            text += "\\ndependencies {\\n    " + dep + "\\n}\\n"
        else:
            pos = match.end()
            text = text[:pos] + "\\n    " + dep + text[pos:]

gradle.write_text(text, encoding="utf-8")
print("Permissions Android, receivers et desugaring configurés.")
