plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")      // Firebase works from here in Kotlin DSL
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.harithaveedhi"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "29.0.14206865"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.harithaveedhi"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
        
        // Inject API key from .env file
        val envFile = rootProject.file("../.env")
        val googleMapsApiKey = if (envFile.exists()) {
            envFile.readLines().firstOrNull { it.startsWith("GOOGLE_MAPS_API_KEY=") }
                ?.substringAfter("=")?.trim()
        } else {
            null
        } ?: project.findProperty("GOOGLE_MAPS_API_KEY") as String?

        manifestPlaceholders["GOOGLE_MAPS_API_KEY"] = googleMapsApiKey ?: ""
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
    implementation("androidx.multidex:multidex:2.0.1")
}
