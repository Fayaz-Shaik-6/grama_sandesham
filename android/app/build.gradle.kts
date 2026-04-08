plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android") version "2.1.0" // upgraded Kotlin
    // Flutter Gradle plugin must be applied after Android + Kotlin
    id("dev.flutter.flutter-gradle-plugin")
    // Firebase / Google services
    id("com.google.gms.google-services")
}

android {
    namespace = "com.venom.grama_sandesham"
    compileSdk = 36   // updated from 34

    compileOptions {
        // Use Java 17
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.venom.grama_sandesham"
        minSdk = 24     // Flutter stable minSdk
        targetSdk = 36  // updated from 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false   // disable code shrinking for development
            isShrinkResources = false // disable resource shrinking for development
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Firebase BoM
    implementation(platform("com.google.firebase:firebase-bom:33.3.0"))

    // Firebase services
    implementation("com.google.firebase:firebase-analytics-ktx")   // Analytics
    implementation("com.google.firebase:firebase-auth-ktx")        // Auth
    implementation("com.google.firebase:firebase-firestore-ktx")   // Firestore
}
