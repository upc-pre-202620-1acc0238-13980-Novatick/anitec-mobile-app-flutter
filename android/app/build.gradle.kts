plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseSigningVariables = listOf(
    "ANITEC_ANDROID_KEYSTORE",
    "ANITEC_ANDROID_STORE_PASSWORD",
    "ANITEC_ANDROID_KEY_ALIAS",
    "ANITEC_ANDROID_KEY_PASSWORD",
)
val releaseSigningValues = releaseSigningVariables.associateWith {
    providers.environmentVariable(it).orNull?.takeIf(String::isNotBlank)
}
val hasReleaseSigning = releaseSigningValues.values.any { it != null }
if (hasReleaseSigning) {
    val missing = releaseSigningVariables.filter { releaseSigningValues[it] == null }
    require(missing.isEmpty()) {
        "Incomplete ANITEC release signing configuration. Missing: ${missing.joinToString()}."
    }
}

android {
    namespace = "pe.novatick.anitec"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "pe.novatick.anitec"
        manifestPlaceholders["appLabel"] = "ANITEC"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("anitecRelease") {
                storeFile = file(releaseSigningValues.getValue("ANITEC_ANDROID_KEYSTORE")!!)
                storePassword = releaseSigningValues.getValue("ANITEC_ANDROID_STORE_PASSWORD")
                keyAlias = releaseSigningValues.getValue("ANITEC_ANDROID_KEY_ALIAS")
                keyPassword = releaseSigningValues.getValue("ANITEC_ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".dev"
            manifestPlaceholders["appLabel"] = "ANITEC Dev"
        }
        getByName("profile") {
            applicationIdSuffix = ".dev"
            manifestPlaceholders["appLabel"] = "ANITEC Dev"
        }
        release {
            signingConfig = signingConfigs.findByName("anitecRelease")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
