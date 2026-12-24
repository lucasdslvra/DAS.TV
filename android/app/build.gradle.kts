import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Signature des builds release (T05, ADR 0022) : variables d'environnement
// en CI (release.yml), sinon android/key.properties en local. Aucun des deux
// n'est versionné. Sans clé, la release est signée avec la clé debug, pour
// que `flutter run --release` marche ; release.yml refuse ce cas.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) FileInputStream(file).use { load(it) }
}

fun signingValue(env: String, property: String): String? =
    System.getenv(env)?.takeIf { it.isNotEmpty() } ?: keystoreProperties.getProperty(property)

val releaseStoreFile = signingValue("DASTV_KEYSTORE_PATH", "storeFile")

// Version d'essai TV (T12, ADR 0035) : `DASTV_ESSAI=true flutter build apk
// --dart-define=DASTV_ESSAI=true`. App séparée, installée à côté de DAStv.
val essai = System.getenv("DASTV_ESSAI") == "true"

android {
    namespace = "io.github.lucasdslvra.dastv"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "io.github.lucasdslvra.dastv"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = if (essai) "DAStv Essai" else "DAStv"
        buildConfigField("boolean", "ESSAI", "$essai")
        if (essai) applicationIdSuffix = ".essai"
    }

    buildFeatures {
        buildConfig = true
    }

    signingConfigs {
        if (releaseStoreFile != null) {
            create("release") {
                storeFile = file(releaseStoreFile)
                storePassword = signingValue("DASTV_KEYSTORE_PASSWORD", "storePassword")
                keyAlias = signingValue("DASTV_KEY_ALIAS", "keyAlias")
                keyPassword = signingValue("DASTV_KEY_PASSWORD", "keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(
                if (releaseStoreFile != null) "release" else "debug",
            )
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

// Lecteur ExoPlayer des TV, version d'essai (T12, ADR 0035).
val media3Version = "1.10.0"

dependencies {
    implementation("androidx.media3:media3-exoplayer:$media3Version")
    implementation("androidx.media3:media3-exoplayer-hls:$media3Version")
    implementation("androidx.media3:media3-ui:$media3Version")
}
