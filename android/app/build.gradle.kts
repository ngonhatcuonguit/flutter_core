import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Never read the old product's key.properties or copy signing material into Git.
val signingFile = rootProject.file("training-signing.properties")
val trainingKey = Properties()
if (signingFile.isFile) {
    signingFile.inputStream().use { trainingKey.load(it) }
}

android {
    namespace = "vn.training.jpbankdemo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "vn.training.jpbankdemo"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (signingFile.isFile) {
            create("training") {
                storeFile = rootProject.file(trainingKey.getProperty("storeFile"))
                storePassword = trainingKey.getProperty("storePassword")
                keyAlias = trainingKey.getProperty("keyAlias")
                keyPassword = trainingKey.getProperty("keyPassword")
            }
        }
    }
    buildTypes {
        release {
            signingConfig = if (signingFile.isFile) {
                signingConfigs.getByName("training")
            } else {
                logger.warn("Using the local debug key for device testing only.")
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}
