import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.security.DigestInputStream;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

static final String TECTONIC_VERSION = "0.16.9";
static final String PDF_NAME = "Kirils_Turkins_CV.pdf";

void main() throws InterruptedException {
    Path sourceFile = Path.of(System.getProperty("jdk.launcher.sourcefile"));
    Path project = sourceFile.toAbsolutePath().getParent();

    try {
        Path compiler = findOrInstallTectonic();
        Path build = Files.createDirectories(project.resolve(".build"));
        Path work = Files.createTempDirectory(build, "cv-");

        compileCv(compiler, project, work);
        checkLayout(work.resolve("cv.log"));

        Path output = Files.createDirectories(project.resolve("output/pdf")).resolve(PDF_NAME);

        replaceFile(work.resolve("cv.log"), build.resolve("cv.log"));
        replaceFile(work.resolve("cv.pdf"), output);

        Files.delete(work);
        IO.println(output);
    } catch (IOException failure) {
        System.err.println("Build failed: " + failure.getMessage());
        System.exit(1);
    }
}

void compileCv(Path compiler, Path project, Path work) throws IOException, InterruptedException {
    var command = new ProcessBuilder(compiler.toString(), "--untrusted", "--keep-logs",
            "--outdir", work.toString(), "cv.tex"
    );
    command.directory(project.toFile()).inheritIO();
    command.environment().putIfAbsent("SOURCE_DATE_EPOCH", "1792627200");

    int exitCode = command.start().waitFor();
    if (exitCode != 0) {
        throw new IOException("Tectonic exited with code " + exitCode + ". See " + work);
    }
}

void checkLayout(Path log) throws IOException {
    var problems = Files.readAllLines(log).stream()
            .filter(line -> line.contains("Overfull \\hbox")
                    || line.contains("Overfull \\vbox")
                    || line.contains("Missing character:"))
            .toList();

    if (!problems.isEmpty()) {
        throw new IOException("Layout checks failed in " + log + "\n" + String.join("\n", problems));
    }
}

Path findOrInstallTectonic() throws IOException, InterruptedException {
    String configured = System.getenv("TECTONIC");
    if (configured != null && !configured.isBlank()) {
        return Path.of(configured).toRealPath();
    }

    Release release = currentRelease();
    Path cache = Path.of(System.getProperty("user.home"), ".cache", "curriculum-vitae",
            TECTONIC_VERSION, release.archiveSuffix());
    Path compiler = cache.resolve(release.executableName());
    if (Files.isExecutable(compiler)) {
        return compiler;
    }

    Files.createDirectories(cache);
    Path staging = Files.createTempDirectory(cache, "install-");
    Path archive = staging.resolve("release.archive");
    Path executable = staging.resolve(release.executableName());
    try {
        IO.println("Downloading Tectonic " + TECTONIC_VERSION);
        downloadVerifiedArchive(release, archive);
        extractExecutable(archive, executable);
        replaceFile(executable, compiler);
        return compiler;
    } finally {
        Files.deleteIfExists(executable);
        Files.deleteIfExists(archive);
        Files.delete(staging);
    }
}

void downloadVerifiedArchive(Release release, Path archive) throws IOException, InterruptedException {
    var request = HttpRequest.newBuilder(release.downloadUri()).GET().build();
    var digest = newSha256Digest();
    try (var client = HttpClient.newBuilder().followRedirects(HttpClient.Redirect.NORMAL).build()) {
        var response = client.send(request, HttpResponse.BodyHandlers.ofInputStream());
        try (var body = new DigestInputStream(response.body(), digest)) {
            if (response.statusCode() != 200) {
                throw new IOException("HTTP " + response.statusCode() + " fetching " + request.uri());
            }
            Files.copy(body, archive);
        }
    }

    String actual = HexFormat.of().formatHex(digest.digest());
    if (!release.sha256().equals(actual)) {
        throw new IOException("Tectonic checksum mismatch for " + release.archiveSuffix());
    }
}

MessageDigest newSha256Digest() {
    try {
        return MessageDigest.getInstance("SHA-256");
    } catch (NoSuchAlgorithmException impossible) {
        throw new AssertionError("Java requires SHA-256 support", impossible);
    }
}

void extractExecutable(Path archive, Path executable) throws IOException, InterruptedException {
    // All pinned archives contain the executable at their root.
    var tar = new ProcessBuilder("tar", "-xf", archive.toString(),
            "-C", executable.getParent().toString(), executable.getFileName().toString());
    if (tar.inheritIO().start().waitFor() != 0) {
        throw new IOException("Could not extract " + executable.getFileName());
    }
    if (!executable.toFile().setExecutable(true)) {
        throw new IOException("Could not mark " + executable + " executable");
    }
}

void replaceFile(Path source, Path target) throws IOException {
    try {
        Files.move(source, target, StandardCopyOption.ATOMIC_MOVE, StandardCopyOption.REPLACE_EXISTING);
    } catch (AtomicMoveNotSupportedException unsupported) {
        Files.move(source, target, StandardCopyOption.REPLACE_EXISTING);
    }
}

record Release(String archiveSuffix, String sha256) {
    String executableName() {
        return archiveSuffix.endsWith(".zip") ? "tectonic.exe" : "tectonic";
    }

    URI downloadUri() {
        return URI.create("https://github.com/tectonic-typesetting/tectonic/releases/download/"
                + "tectonic%40" + TECTONIC_VERSION + "/tectonic-" + TECTONIC_VERSION + "-" + archiveSuffix);
    }
}

Release currentRelease() throws IOException {
    String os = System.getProperty("os.name").toLowerCase(Locale.ROOT);
    String architecture = System.getProperty("os.arch").toLowerCase(Locale.ROOT);
    String arch = switch (architecture) {
        case "amd64" -> "x86_64";
        case "arm64" -> "aarch64";
        default -> architecture;
    };
    String platform = (os.startsWith("windows") ? "windows" : os) + "/" + arch;

    return switch (platform) {
        case "windows/x86_64" -> new Release("x86_64-pc-windows-msvc.zip",
                "131a24604785a9600989a3d91225f597df52ac06f00aeffe86fd529f99ee5cdd");
        case "linux/x86_64" -> new Release("x86_64-unknown-linux-musl.tar.gz",
                "60b13a0826ae7ad9ce34b4a2df06bff2cfcfa6dda8a915477c0cbb84e1a4a902");
        case "linux/aarch64" -> new Release("aarch64-unknown-linux-musl.tar.gz",
                "f9aa39017dbd51f111fdb93dda222178cbe51c8193508fc567b523cc74fff9c1");
        case "mac os x/x86_64" -> new Release("x86_64-apple-darwin.tar.gz",
                "79d8839fa3594bfea9b2bf2ac0a0455bcc4d0de956a5e5c403107e9a72f79e86");
        case "mac os x/aarch64" -> new Release("aarch64-apple-darwin.tar.gz",
                "edb67c61aba768289f6da441c9e6f523cfaff4f8b2a5708523ef29c543f8e88e");
        default -> throw new IOException("Set TECTONIC to the path of a Tectonic executable for " + platform);
    };
}
