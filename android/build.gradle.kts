import org.gradle.api.file.Directory

// Put all Android build outputs under <repo>/build
val newBuildDir: Directory = rootProject.layout.buildDirectory
    .dir("../../build")
    .get()

rootProject.layout.buildDirectory.set(newBuildDir)

// Configure subprojects (like :app)
subprojects {
    // Each subproject gets its own build folder under <repo>/build/<module>
    val newSubBuildDir: Directory = newBuildDir.dir(project.name)
    layout.buildDirectory.set(newSubBuildDir)

    // Ensure :app is always evaluated first
    evaluationDependsOn(":app")
}

// Clean task to delete build folder
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
