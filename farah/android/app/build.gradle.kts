buildTypes {
    release {
        signingConfig = signingConfigs.getByName("debug")
        // ✅ تعطيل الضغط مؤقتاً
        isMinifyEnabled = false
        isShrinkResources = false
    }
}
