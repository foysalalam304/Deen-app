import os, re, sys
root = sys.argv[1]
man = os.path.join(root, 'android/app/src/main/AndroidManifest.xml')
s = open(man, encoding='utf-8').read()
perms = '''    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <uses-permission android:name="android.permission.USE_EXACT_ALARM"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
    <uses-permission android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS"/>
'''
recv = '''        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
            </intent-filter>
        </receiver>
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
'''
assert '<application' in s and '</application>' in s
s = s.replace('<application', perms + '    <application', 1)
s = s.replace('</application>', recv + '    </application>', 1)
s = s.replace('android:label="deen_app"', 'android:label="Deen"')
open(man, 'w', encoding='utf-8').write(s)

kts = os.path.join(root, 'android/app/build.gradle.kts')
grv = os.path.join(root, 'android/app/build.gradle')
if os.path.exists(kts):
    g = open(kts, encoding='utf-8').read()
    g = re.sub(r'compileOptions\s*\{', 'compileOptions {\n        isCoreLibraryDesugaringEnabled = true', g, count=1)
    g += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")\n}\n'
    open(kts, 'w', encoding='utf-8').write(g)
else:
    g = open(grv, encoding='utf-8').read()
    g = re.sub(r'compileOptions\s*\{', 'compileOptions {\n        coreLibraryDesugaringEnabled true', g, count=1)
    g += "\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'\n}\n"
    open(grv, 'w', encoding='utf-8').write(g)
print('Android project configured')

# Some plugins mix Java 11 / Kotlin 1.8 targets. Make this a warning, not an error.
props = os.path.join(root, 'android/gradle.properties')
with open(props, 'a', encoding='utf-8') as f:
    f.write('\nkotlin.jvm.target.validation.mode=warning\n')
print('gradle.properties updated')
