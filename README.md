# SVG to PNG Converter

A PowerShell script that automatically converts SVG files to PNG format using .NET libraries.

## Features

- 🚀 **Automatic Dependency Management** - Downloads and installs required libraries automatically
- 📁 **Batch Processing** - Converts all SVG files in a directory at once
- 🎨 **Preserves Quality** - Maintains original dimensions and quality during conversion
- 💻 **No External Tools Required** - Uses built-in .NET libraries (downloads Svg library as needed)
- ⚡ **Fast and Efficient** - Direct conversion without intermediate steps

## Prerequisites

- Windows PowerShell 5.1 or later
- .NET Framework (typically pre-installed on Windows)
- Internet connection (for first-time library download)

## Usage

1. **Clone or download this repository**

2. **Configure the directory path**
   
   Open `Convert-SVGtoPNG.ps1` and modify the `$directoryPath` variable to point to your SVG files:
   ```powershell
   $directoryPath = "C:\Path\To\Your\SVG\Files"
   ```

3. **Place your SVG files** in the configured directory

4. **Run the script**
   ```powershell
   .\Convert-SVGtoPNG.ps1
   ```

5. **Find your PNG files** in the same directory as the original SVG files

## How It Works

The script:
1. Checks if the specified directory exists (creates it if needed)
2. Downloads the Svg NuGet package and dependencies on first run
3. Scans the directory for all `.svg` files
4. Converts each SVG to PNG format preserving dimensions
5. Saves PNG files with the same base name as the original SVG files

## Dependencies

The script automatically downloads and loads the following libraries:
- **Svg.dll** - SVG rendering library
- **ExCSS.dll** - CSS parser
- **Fizzler.dll** - CSS selector engine
- **System.Buffers.dll** - Buffer management
- **System.Memory.dll** - Memory utilities

Dependencies are downloaded to the temporary folder and persist across runs.

## Example Output

```
Found 3 SVG file(s) to convert
Converting: logo.svg...
  [SUCCESS] Saved: logo.png
Converting: icon.svg...
  [SUCCESS] Saved: icon.png
Converting: settings.svg...
  [SUCCESS] Saved: settings.png

Conversion complete!
```

## Troubleshooting

### Script execution policy error
If you get an execution policy error, run:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Missing dependencies
The script automatically downloads dependencies. If this fails:
- Check your internet connection
- Ensure you have write permissions to the temp folder
- Try running PowerShell as Administrator

## License

This project is provided as-is for personal use.

## Contributing

Feel free to submit issues or pull requests to improve the script!
