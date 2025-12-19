plugins {
    id("com.android.application")
    id("com.google.gms.google-services")   // Firebase
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.healthyway_new"
    compileSdk = 36   // 🔥 Android 13+ notification permission uchun zarur

    defaultConfig {
        applicationId = "com.example.healthyway_new"
        minSdk = flutter.minSdkVersion          // 🔥 minimal shu bo‘lishi kerak
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // 🔥 FCM + flutter_local_notifications ishlashi uchun majburiy
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true    // << bu chiroyli hal qiladi
    }

    kotlinOptions {
        jvmTarget = "17"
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
    // 🔥 Sizda yo‘q edi — endi notification error ketadi
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
