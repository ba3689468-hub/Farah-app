plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    // ✅ تطبيق إضافة Google Services (لـ Firebase)
    id("com.google.gms.google-services")
}

android {
    // ⚠️ تنبيه هام: تأكد أن هذا الاسم يطابق اسم الحزمة في مشروعك وفي ملف google-services.json
    namespace = "com.example.farah" 
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // ⚠️ تنبيه هام: تأكد أن هذا الاسم يطابق اسم الحزمة في مشروعك
        applicationId = "com.example.farah" 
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
