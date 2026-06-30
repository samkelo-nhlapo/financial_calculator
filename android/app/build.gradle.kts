plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val flutterTargetPlatforms = providers.gradleProperty("target-platform")
    .orNull
    ?.split(",")
    ?.map(String::trim)
    ?.filter(String::isNotEmpty)
    .orEmpty()
val onlyX64EmulatorBuild = flutterTargetPlatforms == listOf("android-x64")

android {
    namespace = "com.example.financial_calculator"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Enable core library desugaring for Java 8+ APIs
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        // Use double quotes for the string, not single quotes.
        jvmTarget = "1.8"
    }

    sourceSets {
        getByName("main").java.srcDirs("src/main/kotlin")
    }

    defaultConfig {
        applicationId = "com.example.financial_calculator"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Limit emulator-targeted debug builds to x86_64 so native plugin
        // dependencies do not rebuild unused ABIs during local runs.
        if (onlyX64EmulatorBuild) {
            ndk {
                abiFilters.add("x86_64")
            }
        }

        // Enable multidex for older Android versions
        multiDexEnabled = true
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

// Add the dependency required for library desugaring
dependencies {
    // --- THIS IS THE FIX ---
    // Update the version from 2.0.4 to 2.1.4 as required by the error message.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
