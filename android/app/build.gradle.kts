plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")

    // ✅ Apply Google Services plugin to this module (no apply false here)
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.snutrifysample"
    compileSdk = 36

    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // ✅ This must match the Android package name you registered in Firebase
        applicationId = "com.example.snutrifysample"

        minSdk = flutter.minSdkVersion
        targetSdk = 36

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Signing with debug keys for now
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

// Optional: only needed if you use Firebase from native Android/Kotlin code.
// FlutterFire (Dart) does NOT require this block, but it's safe to keep.
dependencies {
    // Import the Firebase BoM
    implementation(platform("com.google.firebase:firebase-bom:34.6.0"))

    // Example: Analytics
    implementation("com.google.firebase:firebase-analytics")
    // Add other Firebase Android SDKs here if you use them natively
}
