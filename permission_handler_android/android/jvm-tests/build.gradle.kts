plugins {
    java
}

// Run independently of Flutter/AGP:
// ANDROID_JAR=/path/to/android.jar gradle -p permission_handler_android/android/jvm-tests test
// Only the production sources under test are compiled; Android constants are inlined by javac.
repositories {
    google()
    mavenCentral()
    maven("https://storage.googleapis.com/download.flutter.io")
}

val androidxCore by configurations.creating { isTransitive = false }

val androidJar = providers.environmentVariable("ANDROID_JAR")
    .getOrElse("${System.getenv("ANDROID_HOME")}/platforms/android-37.0/android.jar")
check(file(androidJar).isFile) {
    "Set ANDROID_JAR to an installed Android SDK platform's android.jar."
}

java {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
}

sourceSets {
    main {
        java.setSrcDirs(listOf("../src/main/java"))
        java.include(
            "com/baseflow/permissionhandler/BluetoothPermissionSelector.java",
            "com/baseflow/permissionhandler/ErrorCallback.java",
            "com/baseflow/permissionhandler/PermissionConstants.java",
            "com/baseflow/permissionhandler/PermissionManager.java",
            "com/baseflow/permissionhandler/PermissionUtils.java",
        )
    }
}

dependencies {
    androidxCore("androidx.core:core:1.13.1@aar")
    compileOnly(files(androidJar))
    compileOnly("androidx.annotation:annotation-jvm:1.8.1")
    compileOnly(files({ zipTree(androidxCore.singleFile).matching { include("classes.jar") } }))
    implementation("io.flutter:flutter_embedding_debug:1.0.0-95122026668d749d712dbdb069255e7385e5029f") {
        isTransitive = false
    }
    testImplementation(files(androidJar))
    testImplementation("org.junit.jupiter:junit-jupiter:5.10.2")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher:1.10.2")
}

tasks.test {
    useJUnitPlatform()
    testLogging {
        events("passed", "skipped", "failed")
    }
}
