plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.budget_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // AKTIFKAN DESUGARING UNTUK NOTIFIKASI AGAR JALAN DI HP LAMA
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        // Gunakan string "17" secara eksplisit
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.example.budget_app"
        // Pastikan minSdk minimal 21 untuk mendukung library desugaring
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // LIBRARY WAJIB AGAR NOTIFIKASI TIDAK ERROR SAAT BUILD
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3")
}
