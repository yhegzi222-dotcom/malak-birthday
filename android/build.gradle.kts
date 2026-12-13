allprojects {
    // Plugin sub-projects ship their own `buildscript { repositories { … } }`
    // block (google()/mavenCentral() only), which never sees the mirror below
    // and therefore has to pull oversized artifacts over the flaky link. Put
    // the mirror in front of their buildscript classpath as well.
    buildscript {
        repositories {
            maven {
                url = uri(rootProject.layout.projectDirectory.dir("local-maven"))
            }
        }
    }

    repositories {
        // Local mirror for oversized artifacts.
        //
        // This machine intermittently corrupts large sustained TLS streams
        // (`bad_record_mac`), and Gradle's own download retries do not recover
        // from it. Large artifacts are fetched once with a resumable, retrying
        // client and served from here instead. Small artifacts still resolve
        // normally from google()/mavenCentral() below — anything absent from
        // this directory simply falls through.
        maven {
            url = uri(rootProject.layout.projectDirectory.dir("local-maven"))
        }
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
