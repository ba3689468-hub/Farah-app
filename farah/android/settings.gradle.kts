pluginManagement {
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        // ✅ مرايا Aliyun لتجاوز خطأ 429 Too Many Requests
        maven { url = uri("https://maven.aliyun.com/repository/public") }
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        maven { url = uri("https://maven.aliyun.com/repository/gradle-plugin") }
        maven { url = uri("https://maven.aliyun.com/repository/central") }

        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // ✅ تحديث إصدار AGP إلى 9.3.1 (الحد الأدنى المطلوب من Flutter 9.1.1)
    id("com.android.application") version "9.3.1" apply false
    // ✅ تحديث إصدار Kotlin إلى 2.4.20 (الحد الأدنى المطلوب 2.4.10)
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
    // ✅ إضافة Google Services (لـ Firebase)
    id("com.google.gms.google-services") version "4.4.2" apply false
}

include(":app")
