import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Clé de signature de publication, comme pour LinguaCE Keyboard : lue dans
// keystore.properties (dossier android/, jamais versionné) ou, à défaut, dans
// ~/.linguace/. Sans ce fichier, la version « release » est signée avec la clé
// de débogage : bonne pour un essai, refusée par Google Play.
val keystoreFile: File? = listOf(
    rootProject.file("keystore.properties"),
    File(System.getProperty("user.home"), ".linguace/keystore.properties"),
).firstOrNull { it.exists() }
val keystoreProps = Properties().apply {
    keystoreFile?.inputStream()?.use { load(it) }
}

android {
    namespace = "com.linguace.lingua_ce"
    // flutter_local_notifications (rappel de série, tâche #1) exige 34 au
    // minimum — cf. son README sur le "core library desugaring".
    compileSdk = maxOf(flutter.compileSdkVersion, 36)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        // Requis par flutter_local_notifications pour les notifications
        // programmées, compatible avec les versions d'Android antérieures.
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.linguace.lingua_ce"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Le plugin `record` (Studio de prononciation) exige l'API 23 (Android 6.0)
        // au minimum : en dessous, la fusion des manifestes échoue.
        minSdk = maxOf(flutter.minSdkVersion, 23)
        // Google Play exige Android 16 (API 36) pour une nouvelle application
        // depuis le 31 août 2026.
        targetSdk = maxOf(flutter.targetSdkVersion, 36)
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    // Pas de moteur Flutter pour x86 32 bits : sans cette exclusion, Play
    // proposerait à ces appareils une application qui plante au lancement.
    packaging {
        jniLibs {
            excludes += "lib/x86/**"
        }
    }

    signingConfigs {
        if (keystoreProps.containsKey("storeFile")) {
            create("release") {
                // Chemin relatif au dossier du fichier de réglages, ou absolu.
                storeFile = keystoreFile!!.parentFile.resolve(keystoreProps.getProperty("storeFile"))
                storePassword = keystoreProps.getProperty("storePassword")
                keyAlias = keystoreProps.getProperty("keyAlias")
                keyPassword = keystoreProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Requis par flutter_local_notifications (core library desugaring).
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
