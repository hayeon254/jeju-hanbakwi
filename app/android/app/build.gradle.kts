import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 스토어(구글 플레이)에 올릴 출시용 서명 열쇠 정보. android/key.properties 에 두고 git 에 올리지 않습니다.
// 파일이 없으면 release 빌드를 멈춥니다. 연습용으로 debug 열쇠 서명이 꼭 필요하면 환경 변수 ALLOW_DEBUG_SIGNING=1 을 켭니다.
// 왜: debug 열쇠는 누구나 가진 열쇠라, 그걸로 서명한 앱이 퍼지면 남이 "업데이트"를 만들 수 있습니다. (docs/security-review.md #3)
// 만드는 법: docs/store-release.md
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.goldmagnet.jeju_hanbakwi"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.goldmagnet.jeju_hanbakwi"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyProperties.containsKey("storeFile")) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // 열쇠가 없을 때 debug 로 서명은 해 두되, 아래 검사가 ALLOW_DEBUG_SIGNING=1 없이는 빌드를 멈춥니다.
            // (여기서 바로 멈추면 debug 빌드·flutter run 까지 설정 단계에서 깨집니다)
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
            // 코드 줄이기·난독화(R8)는 Flutter 플러그인이 release 에서 이미 켭니다. 꺼지지 않게 분명히 적어 둡니다.
            isMinifyEnabled = true
            isShrinkResources = true
        }
    }
}

// release 결과물(apk·aab)을 만들기 직전에 출시용 열쇠가 있는지 봅니다.
val releaseSigningOk = keyProperties.containsKey("storeFile") ||
    providers.environmentVariable("ALLOW_DEBUG_SIGNING").orNull == "1"
tasks.configureEach {
    if (name == "packageRelease" || name == "signReleaseBundle") {
        val ok = releaseSigningOk // 설정 캐시를 위해 값만 담아 넘깁니다
        doFirst {
            if (!ok) {
                throw GradleException(
                    "android/key.properties 가 없어 출시용 열쇠로 서명할 수 없습니다. docs/store-release.md 를 보세요. " +
                        "연습용 debug 서명이 꼭 필요하면 ALLOW_DEBUG_SIGNING=1 을 켜고 다시 빌드하세요."
                )
            }
        }
    }
}

// Flutter 3.50 의 새 프로젝트 틀(Gradle 9.5 · AGP 9.3 · Java 17)에 맞췄습니다.
// Android Studio 에 든 Java 25 로는 예전 Gradle 8.12 빌드가 되지 않기 때문입니다.
kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
