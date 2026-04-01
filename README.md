# convert2ulaw.sh - Audio Conversion Script for AllStarLink

A robust Bash/SoX converter for creating AllStarLink-ready 8 kHz mono μ-law (.ul) audio from common file formats, with optional silence stripping,optional gain normalization, and safe atomic writes.

## Overview

This script converts various audio formats to μ-law encoded raw audio files optimized for radio communication systems. It features atomic file operations, comprehensive error handling, and optional silence stripping and gain normalization.

## Features

- **Multiple Input Formats**: Supports WAV, MP3, OGG, FLAC, AIFF, and more
- **μ-law Encoding**: G.711 standard for telecommunication systems
- **Atomic Operations**: Safe file conversion with temporary files
- **Error Handling**: Comprehensive validation and error reporting
- **Silence Stripping**: Optional removal of leading/trailing silence
- **Gain Normalization**: Optional audio gain normalization
- **Force Overwrite**: Optional overwrite protection
- **Input Cleanup**: Optional deletion of input files after conversion
- **Professional Quality**: 8000 Hz mono output

## Requirements

### System Dependencies

- **Linux/Unix system** with Bash 4.0+
- **SoX (Sound eXchange)** audio processing utility

### Installing SoX

#### Debian/Ubuntu/Raspberry Pi OS

```bash
sudo apt update
sudo apt install sox
```

#### CentOS/RHEL/Fedora

```bash
sudo yum install sox
# or on newer systems
sudo dnf install sox
```

#### Arch Linux

```bash
sudo pacman -S sox
```

## Installation

### Option 1: System-wide Installation (Recommended)

1. **Copy the script to system bin directory:**

   ```bash
   sudo cp convert2ulaw.sh /usr/local/bin/convert2ulaw
   ```

2. **Make the script executable:**

   ```bash
   sudo chmod +x /usr/local/bin/convert2ulaw
   ```

3. **Verify installation:**

   ```bash
   convert2ulaw -h
   ```

### Option 2: User-local Installation

1. **Create personal bin directory (if it doesn't exist):**

   ```bash
   mkdir -p ~/bin
   ```

2. **Copy the script:**

   ```bash
   cp convert2ulaw.sh ~/bin/convert2ulaw
   ```

3. **Make it executable:**

   ```bash
   chmod +x ~/bin/convert2ulaw
   ```

4. **Add to PATH (add to ~/.bashrc or ~/.profile):**

   ```bash
   echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
   source ~/.bashrc
   ```

### Option 3: Run from Current Directory

```bash
chmod +x convert2ulaw.sh
./convert2ulaw.sh input.wav
```

## Usage

### Basic Syntax

```bash
convert2ulaw [-f] [-s] [-g] [-D] <input_audio_file> [output_filename]
```

### Environment Variables

For advanced silence and gain configuration, you can set these environment variables:

- **`CONVERT_SILENCE_DURATION`**: Silence duration in seconds (default: 0.15)
- **`CONVERT_SILENCE_THRESHOLD`**: Silence threshold percentage (default: 0.5%)
- **`CONVERT_NORM_DB`**: Gain normalization level in dB (optional, e.g., -3, -6)

Both silence variables only take effect when using the `-s` (strip silence) option.
The gain variable only takes effect when using the `-g` (gain normalization) option.

### Parameters

- **`input_audio_file`** (required): Path to the source audio file
- **`output_filename`** (optional): Name of the output file
  - If not specified, defaults to `<input_filename>.ul`

### Options

- **`-f`**: Force overwrite of output file if it exists
- **`-s`**: Strip leading and trailing silence (default: off)
- **`-g`**: Enable gain normalization (default: off)
- **`-D`**: Delete input file after successful conversion (default: off)
- **`-h`**: Show help and usage information

### Examples

#### Basic Conversion

```bash
convert2ulaw announcement.wav
# Creates: announcement.ul
```

#### Specify Output Filename

```bash
convert2ulaw announcement.mp3 custom_name.ul
# Creates: custom_name.ul
```

#### Force Overwrite

```bash
convert2ulaw -f announcement.wav existing_file.ul
# Overwrites: existing_file.ul
```

#### Strip Silence

```bash
convert2ulaw -s announcement.mp3 clean_output.ul
# Removes silence from beginning and end
```

#### Enable Gain Normalization

```bash
convert2ulaw -g announcement.wav normalized_output.ul
# Applies gain normalization to prevent clipping
```

#### Combined Options

```bash
convert2ulaw -f -s announcement.wav existing_file.ul
# Force overwrite and strip silence
```

```bash
convert2ulaw -f -s -g announcement.wav existing_file.ul
# Force overwrite, strip silence, and apply gain normalization
```

#### Delete Input File After Conversion

```bash
convert2ulaw -D announcement.wav
# Converts announcement.wav to announcement.ul and deletes the original

convert2ulaw -D -s -g announcement.mp3 custom_output.ul
# Strip silence, normalize gain, convert, and delete input file
```

#### Custom Gain Normalization

```bash
# Normalize to -3 dB
CONVERT_NORM_DB=-3 convert2ulaw -g announcement.mp3

# Normalize to -6 dB
CONVERT_NORM_DB=-6 convert2ulaw -g announcement.wav

# Default normalization (no specific level)
convert2ulaw -g announcement.wav
```

#### Custom Silence Settings

```bash
# More aggressive silence stripping
CONVERT_SILENCE_DURATION=0.1 CONVERT_SILENCE_THRESHOLD=1% convert2ulaw -s announcement.mp3

# Less aggressive silence stripping
CONVERT_SILENCE_DURATION=0.3 CONVERT_SILENCE_THRESHOLD=0.3% convert2ulaw -s announcement.wav

# Only duration, keep default threshold
CONVERT_SILENCE_DURATION=0.2 convert2ulaw -s input.wav

# Only threshold, keep default duration
CONVERT_SILENCE_THRESHOLD=0.8% convert2ulaw -s input.wav

# Combine custom silence and gain settings with input deletion
CONVERT_SILENCE_DURATION=0.1 CONVERT_SILENCE_THRESHOLD=1% CONVERT_NORM_DB=-3 convert2ulaw -s -g -D input.wav
```

#### Environment Variable Persistence

```bash
# Set for current session
export CONVERT_SILENCE_DURATION=0.1
export CONVERT_SILENCE_THRESHOLD=1%
export CONVERT_NORM_DB=-3
convert2ulaw -s -g file1.wav
convert2ulaw -s -g file2.wav

# Add to ~/.bashrc for permanent settings
echo 'export CONVERT_SILENCE_DURATION=0.1' >> ~/.bashrc
echo 'export CONVERT_SILENCE_THRESHOLD=1%' >> ~/.bashrc
echo 'export CONVERT_NORM_DB=-3' >> ~/.bashrc
```

## Technical Specifications

### Input Formats Supported

SoX supports a wide range of input formats:

- **WAV** (.wav)
- **MP3** (.mp3)
- **OGG Vorbis** (.ogg)
- **FLAC** (.flac)
- **AIFF** (.aiff)
- **AU** (.au)
- **RAW** (.raw)
- And many more...

### Output Format

- **File Extension**: `.ul` (convention for μ-law files)
- **Audio Encoding**: μ-law (G.711 standard)
- **Sample Rate**: 8000 Hz
- **Channels**: Mono (1 channel)
- **Bit Depth**: 8-bit (μ-law compressed)
- **File Type**: Raw audio data (no header)

### Audio Processing

#### Standard Processing

- Resample to 8000 Hz
- Convert to mono
- Apply μ-law encoding
- Normalize audio gain (if -g flag used)

#### With Silence Stripping (-s flag)

- Remove leading silence (configurable duration below threshold)
- Remove trailing silence (configurable duration below threshold)
- Normalize audio gain (if -g flag used)

#### Environment Variables for Silence and Gain Configuration

- **`CONVERT_SILENCE_DURATION`**: Duration in seconds (default: 0.15)
  - Minimum silence duration to consider for removal
  - Accepts decimal values (e.g., 0.1, 0.25, 0.5)
  
- **`CONVERT_SILENCE_THRESHOLD`**: Threshold percentage (default: 0.5%)
  - Audio level below which is considered silence
  - Accepts values with or without % suffix (e.g., 0.5%, 1%, 0.3)

- **`CONVERT_NORM_DB`**: Normalization level in dB (optional)
  - Target level for gain normalization
  - Must be between -96 dB and 0 dB
  - Accepts negative values and 0 (e.g., -3, -6, -12)
  - If not set, uses default SoX normalization

## Use Cases

### AllStarLink Integration

- **Node Announcements**: Convert voice messages for radio nodes
- **Custom Audio Files**: Create personalized audio prompts
- **System Sounds**: Generate alert sounds for node operations
- **Voice Prompts**: Convert recorded messages for IVR systems

### Telecommunications

- **VoIP Systems**: Prepare audio for Voice over IP applications
- **PBX Systems**: Create audio for phone systems
- **Radio Broadcasting**: Convert audio for radio transmission
- **Emergency Alerts**: Generate standardized alert messages

## Error Handling

The script includes comprehensive error handling:

### Validation Checks

- **SoX Availability**: Verifies SoX is installed
- **Input File**: Checks existence, readability, and non-empty
- **Output Directory**: Verifies write permissions
- **File Conflicts**: Prevents accidental overwrites (unless -f used)

### Common Error Messages

#### "sox is not installed"

```bash
Solution: sudo apt install sox  # or appropriate package manager
```

#### "Input file does not exist"

```bash
Solution: Verify the input file path and spelling
```

#### "Input file is not readable"

```bash
Solution: Check file permissions: ls -l input_file
```

#### "Input file is empty"

```bash
Solution: Verify the file contains audio data
```

#### "Cannot write to output directory"

```bash
Solution: Check directory permissions or use sudo
```

#### "Output file already exists"

```bash
Solution: Use -f flag to overwrite or choose different name
```

#### "Conversion failed"

```bash
Solution: Check input file format compatibility and disk space
```

#### Environment Variable Errors

```bash
# Invalid silence duration
"Invalid silence duration: X. Must be a positive number."
Solution: Use a positive decimal number (e.g., 0.1, 0.15, 0.3)

# Invalid silence threshold  
"Invalid silence threshold: X. Must be a number optionally followed by %."
Solution: Use a number with optional % (e.g., 0.5%, 1%, 0.3)

# Invalid normalization level
"Invalid normalization level: X. Must be a number (negative, or 0 dB)."
Solution: Use a negative number or 0 (e.g., -3, -6, -12, 0)

# Invalid normalization range
"Invalid normalization level: X. Must be between -96 dB and 0 dB."
Solution: Use a value within the valid range (e.g., -3, -6, -12)
```

## Exit Codes

- **0**: Success (conversion completed)
- **1**: Runtime error (file issues, conversion failure)
- **2**: Usage error (invalid arguments, help requested)

## Security Considerations

- **Atomic Operations**: Uses temporary files to prevent data corruption
- **Input Validation**: Comprehensive file path and permission checks
- **Safe Cleanup**: Automatic removal of temporary files
- **No External Dependencies**: Minimal attack surface
- **Process Safety**: Multiple instances can run simultaneously

## Performance Notes

- **Processing Time**: Depends on input file size and system performance
- **File Size**: μ-law compression typically reduces file size by ~50%
- **CPU Usage**: Moderate during conversion process
- **Memory Usage**: Low to moderate, depends on input file size
- **Disk Space**: Requires space for both input and temporary files

## Troubleshooting

### Conversion Quality Issues

#### Poor Audio Quality

- Check input source quality
- Verify original file isn't heavily compressed
- Consider adjusting silence thresholds if needed

#### Silence Not Removed

- Verify -s flag is used
- Check if silence exceeds threshold (0.5%)
- Consider adjusting silence parameters in script

#### Gain Not Applied

- Verify -g flag is used
- Check if input audio already has optimal levels
- Gain normalization is disabled by default for safety

### Permission Issues

#### Script Not Found

- Verify installation location
- Check PATH variable: echo $PATH
- Use full path if needed: /usr/local/bin/convert2ulaw

#### Permission Denied

- Make script executable: chmod +x convert2ulaw
- Check directory permissions
- Use sudo if system-wide installation required

### SoX-Specific Issues

#### Unsupported Format

- Check SoX format support: sox --help
- Update SoX: sudo apt update && sudo apt upgrade sox
- Convert to intermediate format first if needed

#### SoX Installation Issues

- Install development packages if needed
- Check system architecture compatibility
- Consider building from source if package unavailable

## Advanced Usage

### Batch Processing

#### Convert Multiple Files with Input Deletion

```bash
# Using find and xargs with input deletion
find . -name "*.wav" -exec convert2ulaw -D {} \;

# Using a loop with input deletion
for file in *.wav; do
    convert2ulaw -s -D "$file"
done

# With gain normalization and custom level, plus input deletion
CONVERT_NORM_DB=-6 for file in *.wav; do
    convert2ulaw -s -g -D "$file"
done
```

#### Parallel Processing

```bash
# Using GNU parallel
ls *.wav | parallel -j 4 convert2ulaw {}

# Using background processes
for file in *.wav; do
    convert2ulaw "$file" &
done
wait
```

### Integration with Other Tools

#### AllStarLink Node Setup

```bash
# Convert and copy to node audio directory
convert2ulaw announcement.wav
cp announcement.ul /etc/asterisk/sounds/
```

#### Automated Processing

```bash
# Watch directory and convert new files
inotifywait -m . -e create --format '%f' |
    while read file; do
        if [[ "$file" =~ \.(wav|mp3|ogg)$ ]]; then
            convert2ulaw -s "$file"
        fi
    done
```

```bash
# Watch directory and convert new files with input deletion
inotifywait -m . -e create --format '%f' |
    while read file; do
        if [[ "$file" =~ \.(wav|mp3|ogg)$ ]]; then
            convert2ulaw -s -g -D "$file"
        fi
    done
```

```bash
# Watch directory with custom gain level and input deletion
CONVERT_NORM_DB=-3 inotifywait -m . -e create --format '%f' |
    while read file; do
        if [[ "$file" =~ \.(wav|mp3|ogg)$ ]]; then
            convert2ulaw -s -g -D "$file"
        fi
    done
```

## Script Customization

### Changing Output Format

Modify the SoX command to output different formats:

```bash
# For WAV output:
-t wav "$TEMP_FILE"

# For different sample rate:
-r 16000 "$TEMP_FILE"
```

## Contributing

To contribute improvements to this script:

1. **Test thoroughly** with various audio formats
2. **Maintain compatibility** with existing AllStarLink systems
3. **Update documentation** for any new features
4. **Follow Bash best practices** for scripting
5. **Consider edge cases** and error conditions

## License

This script follows the same license as the AllStarLink project. Please refer to the project's LICENSE file for specific terms.

## Support

For issues related to:

- **AllStarLink integration**: Contact AllStarLink community
- **SoX issues**: Consult SoX documentation and community
- **Script bugs**: Report to the script maintainer

## Version History

- **v1.0**: Initial release with basic conversion
- **v1.1**: Added atomic file operations and error handling
- **v1.2**: Added silence stripping option (-s flag)
- **v1.3**: Enhanced input validation and documentation
- **v1.4**: Added silence stripping configuration via environment variable
- **v1.4**: Added optional gain normalization via -g flag
- **v1.5**: Added input file deletion option via -D flag

---

*This script is designed specifically for AllStarLink radio networks but can be used for any telecommunication audio conversion needs.*
