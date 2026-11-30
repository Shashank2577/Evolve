plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.showcase.evolve"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications (base_reminders) needs java.time on older Androids.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.showcase.evolve"
        // 26: LiteRT-LM and java.time (base_ai_native). Keep every app on the same floor.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Shared model store (base_models). Must match platform.yaml -> sharedModels,
        // and be identical in every app of the vendor, or they stop sharing models.
        manifestPlaceholders["baseModelsPermission"] = "com.showcase.permission.SHARED_MODELS"
        manifestPlaceholders["baseModelsDiscoveryAction"] = "com.showcase.action.SHARED_MODELS"
    }

    packaging {
        // Compressed in the APK (Android extracts them once at install): the
        // native libraries of the on-device model runtime are most of the app.
        jniLibs.useLegacyPackaging = true
    }

    signingConfigs {
        // The vendor's shared test key (baseApp signing/README.md): every build of
        // every app is signed alike, so sideloaded builds update in place and share
        // models. Public: never publish to a store with it.
        // The public test key is synced from baseApp into signing/showcase-test.jks
        // (./base sync); CI can set the ANDROID_KEYSTORE_* secrets instead. Without it, the debug key is used.
        create("vendorTest") {
            storeFile = rootProject.file("../signing/showcase-test.jks")
            storePassword = "phonedots-test"
            keyAlias = "phonedots-test"
            keyPassword = "phonedots-test"
        }
        // Your release key, from CI secrets (ANDROID_KEYSTORE_BASE64 and friends).
        System.getenv("ANDROID_KEYSTORE_PATH")?.let { keystore ->
            create("release") {
                storeFile = file(keystore)
                storePassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("ANDROID_KEY_ALIAS")
                keyPassword = System.getenv("ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        // Every app of the vendor must be signed with the SAME key: the
        // shared-model permission is signature-level.
        val vendor = signingConfigs.getByName("vendorTest").takeIf { it.storeFile?.exists() == true }
        debug {
            signingConfig = vendor ?: signingConfigs.getByName("debug")
        }
        release {
            signingConfig = signingConfigs.findByName("release") ?: vendor ?: signingConfigs.getByName("debug")
            // Release is arm64 only: every current phone is arm64, and LiteRT-LM
            // (Gemma) brings its native code per ABI. Debug keeps every ABI, so the
            // end-to-end tests run on an x86_64 emulator (.github/workflows/e2e.yml).
            ndk { abiFilters += listOf("arm64-v8a") }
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
