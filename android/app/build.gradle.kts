plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.dini_uygulama"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Desugaring için Java 8 (1.8) standarttır, burayı böyle yapıyoruz.
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8

        // KOTLIN DİLİNDE DOĞRU YAZIM ŞEKLİ BUDUR:
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_1_8.toString()
    }

    defaultConfig {
        // Uygulama ID'niz
        applicationId = "com.example.dini_uygulama"
        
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
    // KOTLIN DİLİNDE DOĞRU YAZIM ŞEKLİ BUDUR (Parantez ve tırnak işaretlerine dikkat):
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3")
}