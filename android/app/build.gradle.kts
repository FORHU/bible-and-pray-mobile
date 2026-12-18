import java.util.Properties
import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") apply false
}

// Builds with OFFLINE_SANDBOX=true get their own app id (see the debug build type below).
val dartDefines = providers.gradleProperty("dart-defines").orNull.orEmpty().split(",")
val offlineSandbox = Base64.getEncoder().encodeToString("OFFLINE_SANDBOX=true".toByteArray()) in dartDefines

// Push notifications need the Firebase project's google-services.json in this folder. Without
// it the app builds and runs as before, with notifications off. The offline test build has
// another app id that the Firebase project doesn't list, so it skips push too.
if (file("google-services.json").exists() && !offlineSandbox) {
    apply(plugin = "com.google.gms.google-services")
}

android {
    namespace = "com.forhu.biblenprayer"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications (push notifications shown while the app is open) needs it.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.forhu.biblenprayer"
        manifestPlaceholders["appLabel"] = "biblenprayer"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("upload") {
            val propertiesFile = rootProject.file("key.properties")
            val ciStoreFile = System.getenv("ANDROID_UPLOAD_STORE_FILE")
            if (ciStoreFile != null) {
                storeFile = file(ciStoreFile)
                storePassword = System.getenv("ANDROID_UPLOAD_STORE_PASSWORD")
                keyAlias = System.getenv("ANDROID_UPLOAD_KEY_ALIAS")
                keyPassword = System.getenv("ANDROID_UPLOAD_KEY_PASSWORD")
            } else if (propertiesFile.exists()) {
                val properties = Properties()
                propertiesFile.inputStream().use { properties.load(it) }
                storeFile = rootProject.file(properties.getProperty("storeFile"))
                storePassword = properties.getProperty("storePassword")
                keyAlias = properties.getProperty("keyAlias")
                keyPassword = properties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            if (offlineSandbox) {
                applicationIdSuffix = ".offlinetest"
                manifestPlaceholders["appLabel"] = "Bible Offline Test"
            }
        }
        release {
            signingConfig = signingConfigs.getByName("upload")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
