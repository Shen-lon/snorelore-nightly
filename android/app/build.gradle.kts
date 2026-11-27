plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Opt-in personal build installs alongside the upstream APK, preserving its data.
val nightlyBuild = providers.gradleProperty("nightlyBuild").orNull == "true"

android {
    testOptions { unitTests.isIncludeAndroidResources = true }
    namespace = "com.davenicoll.snorelore"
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
        applicationId = if (nightlyBuild) "com.davenicoll.snorelore.nightly" else "com.davenicoll.snorelore"
        manifestPlaceholders["appLabel"] = if (nightlyBuild) "SnoreLore Nightly" else "SnoreLore"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            if (nightlyBuild) {
                ndk {
                    abiFilters.clear()
                    abiFilters += "arm64-v8a"
                }
            }
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }

    applicationVariants.all {
        val variant = this
        variant.outputs.map { it as com.android.build.gradle.internal.api.BaseVariantOutputImpl }
            .forEach { output ->
                output.outputFileName = "snorelore-${variant.versionName}.apk"
            }
    }
}

dependencies {
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.robolectric:robolectric:4.18.1")
}

flutter {
    source = "../.."
}
