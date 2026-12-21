import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import {
  appendFileSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { validateReleaseArtifact } from "./validate-release-artifact.mjs";
import { dataFeatureConsumers } from "./data-feature-consumers.mjs";

const repoRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const packageJson = JSON.parse(readFileSync(path.join(repoRoot, "package.json"), "utf8"));
const compilerVersion = "13.0.0-alpha.7";
if (
  packageJson.devDependencies.rescript !== compilerVersion ||
  packageJson.peerDependencies.rescript !== ">=13.0.0-alpha.7 <13.0.0"
) {
  throw new Error("The tested compiler and package peer range are inconsistent.");
}
const requiredFiles = ["LICENSE", "README.md", "package.json", "rescript.json"];
const forbiddenPaths = /^(?:tests|scripts|docs|\.github|node_modules|lib|dist)\//;

const runCommand = (command, args, cwd) => {
  const result = spawnSync(command, args, { cwd, encoding: "utf8" });
  const output = `${result.stdout ?? ""}\n${result.stderr ?? ""}`;
  if (result.error || result.status !== 0) {
    throw new Error(`${command} ${args.join(" ")} failed.\n${result.error?.message ?? output}`);
  }
  return output;
};

const validateTarballFiles = (files) => {
  const paths = files.map(({ path: filePath }) => filePath);
  const missingFiles = requiredFiles.filter((filePath) => !paths.includes(filePath));
  const invalidFiles = paths.filter(
    (filePath) =>
      forbiddenPaths.test(filePath) ||
      (!requiredFiles.includes(filePath) &&
        !(filePath.startsWith("src/") && /\.(?:res|resi)$/.test(filePath)) &&
        filePath !== "LICENSE" &&
        filePath !== "README.md"),
  );
  if (missingFiles.length > 0 || invalidFiles.length > 0) {
    throw new Error(
      `Unexpected package contents. Missing: ${missingFiles.join(", ") || "none"}. Unexpected: ${invalidFiles.join(", ") || "none"}.`,
    );
  }
  if (!paths.some((filePath) => filePath.startsWith("src/") && filePath.endsWith(".res"))) {
    throw new Error("The package tarball contains no ReScript source files.");
  }
  if (!paths.some((filePath) => filePath.startsWith("src/") && filePath.endsWith(".resi"))) {
    throw new Error("The package tarball contains no ReScript interface files.");
  }
};

const nativeRecordFixture = "tests/browser/NativeAPI__test.res";
const observerEntriesFixture = "tests/browser/ObserverEntries__test.res";
const visualViewportFixture = "tests/browser/VisualViewport__test.res";

const writeProject = (directory, sourceFile, features, warningErrors = "+8") => {
  const sourceDirectory = path.join(directory, "src");
  const fixturePath = path.resolve(repoRoot, sourceFile);
  if (
    sourceFile !== nativeRecordFixture &&
    sourceFile !== observerEntriesFixture &&
    sourceFile !== visualViewportFixture &&
    !fixturePath.startsWith(`${path.join(repoRoot, "scripts")}${path.sep}`)
  ) {
    throw new Error(`Unexpected consumer fixture: ${sourceFile}`);
  }
  mkdirSync(sourceDirectory, { recursive: true });
  writeFileSync(path.join(directory, "package.json"), '{"type":"module"}\n');
  writeFileSync(
    path.join(directory, "rescript.json"),
    `${JSON.stringify(
      {
        name: "packed-webapi-consumer",
        sources: [{ dir: "src" }],
        dependencies:
          features === null ? ["@rescript/webapi"] : [{ name: "@rescript/webapi", features }],
        "experimental-features": { LetUnwrap: true },
        warnings: { error: warningErrors },
        "package-specs": { module: "esmodule", "in-source": true },
      },
      null,
      2,
    )}\n`,
  );
  writeFileSync(path.join(sourceDirectory, "Consumer.res"), readFileSync(fixturePath));
};

const compilerCli = (directory) =>
  path.join(directory, "node_modules", "rescript", "cli", "rescript.js");

const compile = (directory, expectedFailure = null) => {
  const cli = compilerCli(directory);
  const clean = spawnSync(process.execPath, [cli, "clean"], { cwd: directory });
  if (clean.status !== 0) {
    throw new Error("Installed compiler failed to clean the consumer project.");
  }
  const result = spawnSync(process.execPath, [cli, "build", "--prod"], {
    cwd: directory,
    encoding: "utf8",
  });
  const output = `${result.stdout ?? ""}\n${result.stderr ?? ""}`
    .replace(/\u001b\[[0-9;]*m/g, "")
    .replace(/\s+/g, " ");
  if (expectedFailure === null && result.status !== 0) {
    throw new Error(`Consumer failed to compile:\n${output}`);
  }
  const diagnosticMatches =
    expectedFailure instanceof RegExp
      ? expectedFailure.test(output)
      : typeof expectedFailure === "string" && output.includes(expectedFailure);
  if (expectedFailure !== null && (result.status === 0 || !diagnosticMatches)) {
    throw new Error(
      `Consumer did not fail with the expected diagnostic ${expectedFailure}; exit status ${result.status}:\n${output}`,
    );
  }
  return output;
};

// Pin the alpha.7 diagnostics; revisit when private fields allow warning-free mutation.
const checkNativeRecordWrites = (directory) => {
  const features = ["WebAPI.URL", "WebAPI.Fetch", "WebAPI.Canvas", "WebAPI.Window"];
  writeProject(directory, nativeRecordFixture, features);
  const output = compile(directory);
  const fields = ["hash", "height", "id", "pathname", "width"];
  assert.deepEqual(
    output.match(/Warning number \d+/g),
    fields.map(() => "Warning number 111"),
    output,
  );
  assert.deepEqual(
    Array.from(
      output.matchAll(/Mutation of private record field "([^"]+)"/g),
      (match) => match[1],
    ).sort(),
    fields,
    output,
  );

  writeProject(directory, nativeRecordFixture, features, "+8+111");
  compile(directory, "Warning number 111 (configured as error)");
  console.log("[ok] packed native writes warn on alpha.7 and fail with warning 111 as an error");
};

const checkScopedWarning = (directory) => {
  writeProject(directory, "scripts/consumer-scoped-warning.res", ["WebAPI.URL"], "+8+111");
  compile(directory);
  runCommand(process.execPath, ["src/Consumer.js"], directory);

  // The next binding in the same module must still treat warning 111 as an error.
  appendFileSync(
    path.join(directory, "src/Consumer.res"),
    '\nlet update = () => { copy.pathname = "/updated" }\n',
  );
  const output = compile(directory, "Warning number 111 (configured as error)");
  assert.match(output, /Mutation of private record field "pathname"/);
  console.log("[ok] warning 111 suppression is local to the annotated consumer binding");
};

const verifyUnsupportedCompiler = (directory, tarballPath, version) => {
  mkdirSync(directory);
  writeFileSync(path.join(directory, "package.json"), '{"type":"module"}\n');
  const result = spawnSync(
    "npm",
    ["install", "--no-audit", "--no-fund", "--no-save", tarballPath, `rescript@${version}`],
    { cwd: directory, encoding: "utf8" },
  );
  const output = `${result.stdout ?? ""}\n${result.stderr ?? ""}`;
  if (
    result.status === 0 ||
    !output.includes("@rescript/webapi") ||
    !output.includes(">=13.0.0-alpha.7 <13.0.0")
  ) {
    throw new Error(
      `Unsupported compiler installation did not explain the peer constraint:\n${output}`,
    );
  }
};

const checkConsumers = async () => {
  const tempDirectory = mkdtempSync(path.join(os.tmpdir(), "webapi-packed-consumer-"));
  try {
    const negativeOnly = process.argv.includes("--negative-only");
    const suppliedArtifact = process.argv.slice(2).find((argument) => !argument.startsWith("--"));
    let tarballPath;
    let packagedFiles;
    if (suppliedArtifact === undefined) {
      const packOutput = runCommand(
        "npm",
        ["pack", "--json", "--pack-destination", tempDirectory],
        repoRoot,
      );
      const [pack] = JSON.parse(packOutput);
      tarballPath = path.join(tempDirectory, pack.filename);
      packagedFiles = pack.files;
    } else {
      tarballPath = path.resolve(repoRoot, suppliedArtifact);
      if (!existsSync(tarballPath)) {
        throw new Error(`Packed artifact does not exist: ${tarballPath}`);
      }
      packagedFiles = runCommand("tar", ["-tzf", tarballPath], repoRoot)
        .split(/\r?\n/)
        .filter((filePath) => filePath.startsWith("package/"))
        .map((filePath) => ({ path: filePath.slice("package/".length) }));
    }
    validateTarballFiles(packagedFiles);
    const packedMetadata =
      suppliedArtifact === undefined
        ? packageJson
        : JSON.parse(runCommand("tar", ["-xOf", tarballPath, "package/package.json"], repoRoot));
    const artifactErrors = validateReleaseArtifact(
      { name: packageJson.name, version: packageJson.version },
      packedMetadata,
    );
    if (artifactErrors.length > 0) {
      throw new Error(`Packed artifact is not publishable:\n${artifactErrors.join("\n")}`);
    }
    const projectDirectory = path.join(tempDirectory, "project");
    mkdirSync(projectDirectory);
    writeFileSync(path.join(projectDirectory, "package.json"), '{"type":"module"}\n');
    runCommand(
      "npm",
      [
        "install",
        "--no-audit",
        "--no-fund",
        "--no-save",
        tarballPath,
        `rescript@${compilerVersion}`,
      ],
      projectDirectory,
    );
    console.log(`[ok] installed tarball with supported ReScript ${compilerVersion}`);

    for (const version of ["12.3.1", "13.0.0-alpha.5"]) {
      verifyUnsupportedCompiler(
        path.join(tempDirectory, `unsupported-${version}`),
        tarballPath,
        version,
      );
      console.log(`[ok] unsupported ReScript ${version} rejected with peer-range diagnostic`);
    }

    if (!negativeOnly) {
      const scenarios = [
        ...dataFeatureConsumers.map((consumer) => ({
          ...consumer,
          fixture: `scripts/${consumer.fixture}`,
          expectedFailure:
            consumer.missingModule === undefined
              ? null
              : `The module or file WebAPI.${consumer.missingModule} can\'t be found.`,
        })),
        { name: "default", fixture: "scripts/consumer-default.res", features: null },
        {
          name: "Window-only VisualViewport",
          fixture: visualViewportFixture,
          features: ["WebAPI.Window"],
        },
        {
          name: "observer entries and options",
          fixture: observerEntriesFixture,
          features: ["WebAPI.Observers"],
        },
        {
          name: "stream handle identities",
          fixture: "scripts/consumer-stream-handles.res",
          features: ["WebAPI.File"],
        },
        {
          name: "MessageEvent and NodeFilter constructors",
          fixture: "scripts/consumer-message-event-node-filter.res",
          features: ["WebAPI.Messaging", "WebAPI.DOMNodes"],
        },
        {
          name: "checked Canvas and observer union projections",
          fixture: "scripts/consumer-union-projections.res",
          features: ["WebAPI.Canvas", "WebAPI.Observers"],
        },
        {
          name: "concrete public types",
          fixture: "scripts/consumer-concrete-types.res",
          features: null,
        },
        {
          name: "Fetch-only",
          fixture: "scripts/consumer-fetch.res",
          features: ["WebAPI.Fetch"],
        },
        {
          name: "SafeFetch",
          fixture: "scripts/consumer-safe-fetch.res",
          features: ["WebAPI.SafeFetch"],
        },
        {
          name: "Crypto",
          fixture: "scripts/consumer-crypto.res",
          features: ["WebAPI.Crypto"],
        },
        {
          name: "Navigator and Media",
          fixture: "scripts/consumer-navigator-media.res",
          features: ["WebAPI.Navigator", "WebAPI.Media"],
        },
        {
          name: "WebVTT",
          fixture: "scripts/consumer-webvtt.res",
          features: ["WebAPI.Media"],
        },
        {
          name: "Fetch-only SafeFetch rejection",
          fixture: "scripts/consumer-safe-fetch-disabled.res",
          features: ["WebAPI.Fetch"],
          expectedFailure: /The module or file (?:WebAPI\.)?SafeFetch can't be found\./,
        },
      ];

      for (const scenario of scenarios) {
        writeProject(projectDirectory, scenario.fixture, scenario.features);
        compile(projectDirectory, scenario.expectedFailure ?? null);
        console.log(`[ok] packed ${scenario.name} consumer`);
      }

      checkNativeRecordWrites(projectDirectory);
      checkScopedWarning(projectDirectory);

      writeProject(projectDirectory, "scripts/consumer-runtime.res", ["WebAPI.Fetch"]);
      compile(projectDirectory);
      runCommand(
        process.execPath,
        [
          "--input-type=module",
          "--eval",
          `await import(${JSON.stringify(pathToFileURL(path.join(projectDirectory, "src/Consumer.js")).href)})`,
        ],
        projectDirectory,
      );
      console.log(`[ok] packed consumer runtime using ReScript ${compilerVersion}`);
      writeProject(projectDirectory, "scripts/consumer-data-form-runtime.res", ["WebAPI.FormData"]);
      compile(projectDirectory);
      runCommand(
        process.execPath,
        [
          "--input-type=module",
          "--eval",
          `await import(${JSON.stringify(pathToFileURL(path.join(projectDirectory, "src/Consumer.js")).href)} + "?formdata")`,
        ],
        projectDirectory,
      );
      console.log("[ok] packed narrow FormData runtime");
    }

    const negativeCases = JSON.parse(
      readFileSync(path.join(repoRoot, "scripts/negative-fixtures.json"), "utf8"),
    );
    if (negativeOnly && negativeCases.length === 0) {
      throw new Error("No negative consumer fixtures are registered.");
    }
    for (const negativeCase of negativeCases) {
      writeProject(projectDirectory, negativeCase.fixture, negativeCase.features);
      compile(projectDirectory, negativeCase.expectedDiagnostic);
      console.log(`[ok] expected rejection: ${negativeCase.name}`);
    }
    console.log(`[ok] tarball contents (${packagedFiles.length} files)`);
  } finally {
    rmSync(tempDirectory, { recursive: true, force: true });
  }
};

checkConsumers().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
