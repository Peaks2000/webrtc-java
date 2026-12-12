allprojects {
    group = "dev.kastle.webrtc"
    version = rootProject.property("version") as String

    repositories {
        mavenCentral()
    }
}
