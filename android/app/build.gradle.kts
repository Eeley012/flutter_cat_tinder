plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.eeley012.flutter_cat_tinder"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Идентичность установленного приложения (решение Р11 в docs/spec.md).
        // Отличается от namespace выше намеренно: namespace задаёт лишь пакет
        // генерируемых классов R и BuildConfig и остаётся шаблонным.
        applicationId = "com.eeley012.cattinder"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // versionCode и versionName берутся из version в pubspec.yaml
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Release подписывается debug-ключом осознанно: APK устанавливается
            // сайдлоадом, публикация в сторе не планируется. Свой keystore, если
            // появится, в репозиторий не попадёт — он перечислен в .gitignore.
            signingConfig = signingConfigs.getByName("debug")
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
