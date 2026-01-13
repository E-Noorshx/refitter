Refitter Batch Automation Script

This Windows batch script automates the installation and execution of Refitter
, a .NET code generation tool. It downloads a Spec.json file from a user-provided URL, runs Refitter to generate client and contract code, and organizes the output in a timestamped directory.

Features

Automatically checks if Refitter is installed and functional.

Installs Refitter via dotnet tool if not present or broken.

Creates a timestamped working directory for each run.

Downloads a Spec.json specification file from a URL.

Runs Refitter with custom options for namespaces, output paths, serialization, and more.

Handles common errors with clear messages.

Prerequisites

Windows OS

.NET SDK
 installed and available in PATH

curl installed (for downloading Spec.json)

Usage

Open Command Prompt.

Navigate to the folder containing the batch script.

Run the script:

refitter-script.bat


Enter the URL to your Spec.json when prompted:

Enter Spec.json URL:


The script will:

Check or install Refitter.

Create a timestamped working directory (e.g., refitter-20260113-143005).

Download Spec.json into that directory.

Run Refitter with predefined options.

Save generated output in subfolders:

Sample\resolver – generated client code

Sample\contracts – generated contract models

Once complete, the script will display the output directory.

Script Options in Refitter

The script runs Refitter with the following options:

Option	Description
--namespace	Namespace for generated client code
--contracts-namespace	Namespace for generated contract models
--output	Directory for client code
--contracts-output	Directory for contracts
--use-api-response	Uses API response types
--cancellation-tokens	Enables cancellation token support
--no-accept-headers	Disables Accept headers in requests
--use-iso-date-format	Uses ISO date format for serialization
--no-deprecated-operations	Excludes deprecated operations
--no-banner	Suppresses banner output
--use-polymorphic-serialization	Enables polymorphic serialization
--no-operation-headers	Excludes operation headers
Error Handling

If Refitter installation fails, the script exits with an error.

If Spec.json cannot be downloaded, the script exits with an error.

If Refitter execution fails, the script exits with an error.

Notes

The script temporarily configures a NuGet config file to ensure Refitter installation.

Each execution creates a separate timestamped folder to avoid overwriting previous runs.

License

This script is provided "as-is" without warranty. You can modify it for personal or organizational use.
