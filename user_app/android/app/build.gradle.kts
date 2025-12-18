plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") // สำหรับ Firebase
}

android {
    namespace = "com.maid.user"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.maid.user"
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

dependencies {
    // ใช้ Firebase BoM เพื่อจัดการเวอร์ชันอัตโนมัติ
    implementation(platform("com.google.firebase:firebase-bom:34.1.0"))
    // ตัวอย่าง: ใช้ Firebase Analytics
    implementation("com.google.firebase:firebase-analytics")
    // เพิ่ม Firebase SDK อื่นๆ ตามต้องการ
    // https://firebase.google.com/docs/android/setup#available-libraries
}