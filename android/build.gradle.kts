allprojects {
    repositories {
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

// Set namespace for android library modules as soon as the com.android.library plugin is applied.
// This ensures older plugin modules in pub cache that lack a namespace will get one before AGP creates variants.
subprojects {
    plugins.withId("com.android.library") {
        try {
            val clazz = Class.forName("com.android.build.gradle.LibraryExtension")
            val extension = project.extensions.findByType(clazz)
            if (extension != null) {
                val nsMethod = clazz.getDeclaredMethod("setNamespace", String::class.java)
                nsMethod.invoke(extension, "com.sample.edgedetection")
                println("Set namespace for android library module: ${project.name}")
            }
        } catch (e: Exception) {
            println("Warning: could not set namespace on project ${project.name}: ${e.message}")
        }
    }
}

// Workaround: some older plugin modules (in pub cache) lack the 'namespace' property
// required by newer Android Gradle Plugin versions. When building, detect the
// edge_detection plugin module and set a namespace so AGP can configure it.
// Use gradle.projectsEvaluated to perform the namespace patch after all projects are configured
gradle.projectsEvaluated {
    subprojects.forEach { proj ->
        try {
            if (proj.name == "edge_detection") {
                val clazz = Class.forName("com.android.build.gradle.LibraryExtension")
                val extension = proj.extensions.findByType(clazz)
                if (extension != null) {
                    val nsMethod = clazz.getDeclaredMethod("setNamespace", String::class.java)
                    nsMethod.invoke(extension, "com.sample.edgedetection")
                    println("Patched namespace for plugin module: ${proj.name}")
                }
            }
        } catch (e: Exception) {
            println("Warning: unable to set namespace for edge_detection plugin: ${e.message}")
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// Ensure Kotlin JVM target is consistent across plugin modules and align with the Java toolchain (use Java 17).
// Also avoid incremental Kotlin compilation across mixed drive roots which can cause cache issues for local pub-cache plugins.
subprojects {
    try {
        tasks.withType(org.jetbrains.kotlin.gradle.tasks.KotlinCompile::class.java).configureEach {
            kotlinOptions {
                // Use Java 1.8/Kotlin 1.8 target for compatibility with many plugins in the pub cache.
                // If you move plugins into a local path inside the workspace or update them upstream,
                // consider switching to a newer JVM target (e.g., 17) and using the Kotlin JVM toolchain.
                jvmTarget = "1.8"
            }
        }
    } catch (e: Exception) {
        println("Warning: could not configure Kotlin jvmTarget for subprojects: ${e.message}")
    }
}

// Align Java compilation target to Java 17 for all subprojects so Kotlin and Java targets match.
subprojects {
    try {
        tasks.withType(JavaCompile::class.java).configureEach {
            sourceCompatibility = "1.8"
            targetCompatibility = "1.8"
        }
    } catch (e: Exception) {
        println("Warning: could not configure Java compile target for subprojects: ${e.message}")
    }
}
