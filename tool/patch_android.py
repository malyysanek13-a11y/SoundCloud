import glob, re
import os

# Force compileSdk >= 36 for every plugin module (Gradle init script)
init_dir = os.path.expanduser('~/.gradle/init.d')
os.makedirs(init_dir, exist_ok=True)
with open(os.path.join(init_dir, 'force_compile_sdk.gradle'), 'w', encoding='utf-8') as f:
    f.write("""allprojects {
    afterEvaluate { p ->
        def ext = p.extensions.findByName('android')
        if (ext != null) {
            def need = true
            try {
                def digits = ext.compileSdkVersion.toString().replaceAll('[^0-9]', '')
                if (!digits.isEmpty() && digits.toInteger() >= 36) { need = false }
            } catch (Throwable e) { }
            if (need) {
                try { ext.compileSdkVersion 36 } catch (Throwable e1) {
                    try { ext.compileSdk = 36 } catch (Throwable e2) { }
                }
            }
        }
    }
}
""")
print('init script written')


# raise minSdk (some plugins need API 23+)
for g in glob.glob('android/app/build.gradle*'):
    t = open(g, encoding='utf-8').read()
    n = re.sub(r'minSdk(Version)?(\s*=\s*|\s+)flutter\.minSdkVersion', lambda m: 'minSdk' + (m.group(1) or '') + m.group(2) + '24', t)
    if n != t:
        open(g, 'w', encoding='utf-8').write(n)
        print('minSdk set in', g)
mp = 'android/app/src/main/AndroidManifest.xml'
m = open(mp, encoding='utf-8').read()
if 'xmlns:tools' not in m:
    m = m.replace('<manifest ', '<manifest xmlns:tools="http://schemas.android.com/tools" ', 1)
perms = '''    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
'''
m = m.replace('<application', perms + '    <application', 1)
m = re.sub(r'android:label="[^"]*"', 'android:label="SoundCloud rain"', m, count=1)
svc = '''        <service android:name="com.ryanheise.audioservice.AudioService"
            android:foregroundServiceType="mediaPlayback"
            android:exported="true" tools:ignore="Instantiatable">
            <intent-filter>
                <action android:name="android.media.browse.MediaBrowserService"/>
            </intent-filter>
        </service>
        <receiver android:name="com.ryanheise.audioservice.MediaButtonReceiver"
            android:exported="true" tools:ignore="Instantiatable">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON"/>
            </intent-filter>
        </receiver>
'''
m = m.replace('</application>', svc + '    </application>', 1)
open(mp, 'w', encoding='utf-8').write(m)

for f in glob.glob('android/app/src/main/**/MainActivity.kt', recursive=True):
    pkg = re.search(r'^package\s+(\S+)', open(f, encoding='utf-8').read(), re.M).group(1)
    open(f, 'w', encoding='utf-8').write(
        f'package {pkg}\n\nimport com.ryanheise.audioservice.AudioServiceActivity\n\nclass MainActivity : AudioServiceActivity()\n')
    print('patched', f)
