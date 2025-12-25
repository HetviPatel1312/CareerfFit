plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

val flutterVersionCode: Int = (project.findProperty("flutterVersionCode") as String).toInt()
val flutterVersionName: String = project.findProperty("flutterVersionName") as String

android {
    namespace = "com.example.careerfit_frontend"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.example.careerfit_frontend"
        minSdk = flutter.minSdkVersion
        targetSdk = 34
        versionCode = flutterVersionCode
        versionName = flutterVersionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    kotlinOptions {
        jvmTarget = "11"
    }
}

flutter {
    source = "../.."
}
