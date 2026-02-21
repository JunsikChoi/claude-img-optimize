# img-optimize

A Claude Code skill that optimizes images before reading to reduce token cost and avoid API limits.

Claude charges tokens proportional to image pixel area: `(width x height) / 750`. A 4K screenshot costs ~11,000 tokens. This skill automatically resizes images to an optimal resolution (~1,590 tokens) or extracts text via OCR (~90% token savings for text-heavy screenshots).

## Features

- **Auto-resize** images to optimal dimensions for Claude (1092px max)
- **Batch processing** with auto-adjustment for 20+ images (1000px max)
- **OCR extraction** via Tesseract for text-heavy screenshots
- **Multi-language OCR** support (English, Korean, etc.)
- **Batch warnings** for 100+ image sets exceeding API limits

## Quick Install

```bash
curl -fsSL https://raw.githubusercontent.com/JunsikChoi/claude-img-optimize/main/install.sh | bash
```

Or manually:

```bash
git clone https://github.com/JunsikChoi/claude-img-optimize.git
cd claude-img-optimize
bash install.sh
```

## Requirements

- Python 3.8+
- [Pillow](https://python-pillow.org/) (installed automatically)
- [Tesseract OCR](https://github.com/tesseract-ocr/tesseract) (optional, for `--ocr` mode)

## Usage

### As a Claude Code Skill

Once installed, Claude will automatically discover and use the skill when you ask it to read images:

```
/img screenshot.png                    # Resize and read
/img --dir ./screenshots               # Process entire directory
/img --ocr screenshot.png              # Extract text via OCR
/img --ocr --lang kor image.png        # Korean OCR
```

### As a Standalone CLI

```bash
img-optimize image.png                    # Single file
img-optimize *.png                        # Multiple files
img-optimize --dir ./screenshots          # Directory
img-optimize --max-dim 800 image.png      # Custom max dimension
img-optimize --ocr image.png              # OCR extraction
img-optimize --ocr --lang eng+kor *.png   # Multi-language OCR
```

### Output

Resized images are saved to `/tmp/claude-images/`. OCR text files go to `/tmp/claude-ocr/`.

```
$ img-optimize --dir ./screenshots
[!] 25 images detected. Auto-reducing max_dim to 1000px
[OK] screen1.png: 3840x2160 → 1000x562, 11,059 → 749 tokens (-93%)
[OK] screen2.png: 1920x1080 → 1000x562, 2,764 → 749 tokens (-72%)
...

--- Summary ---
Files: 25
Tokens: 158,400 → 18,725 (88% saved)
Output: /tmp/claude-images/
```

## How It Works

### Token Cost Formula

Claude's image token cost is `(width x height) / 750`. This means:

| Resolution | Tokens | Cost Relative |
|-----------|--------|--------------|
| 3840x2160 (4K) | 11,059 | 7x |
| 1920x1080 (FHD) | 2,764 | 1.7x |
| **1092x1092 (optimal)** | **1,590** | **1x** |
| 800x600 | 640 | 0.4x |

### API Limits

| Limit | Value |
|-------|-------|
| Max images per request | 100 |
| Max size per image | 5 MB |
| Total request size | 32 MB |
| Resolution limit (20+ images) | 2000x2000 px |

### Processing Modes

**Resize mode** (default): Scales images down to 1092px max dimension using Lanczos resampling, preserving aspect ratio. Quality set to 90 for optimal file size.

**OCR mode** (`--ocr`): Extracts text using Tesseract, producing `.txt` files and a combined `_combined.txt`. Ideal for code screenshots, terminal output, or document images where visual fidelity isn't needed.

## Installation Details

The installer does the following:

1. Installs `Pillow` via pip
2. Copies `img-optimize` to `~/.local/bin/` (with execute permission)
3. Copies `SKILL.md` to `~/.claude/skills/img-optimize/`

For OCR support, install Tesseract separately:

```bash
# Ubuntu/Debian
sudo apt install tesseract-ocr

# macOS
brew install tesseract

# Additional languages (e.g., Korean)
sudo apt install tesseract-ocr-kor   # Ubuntu
brew install tesseract-lang           # macOS (all languages)
```

## Uninstall

```bash
rm ~/.local/bin/img-optimize
rm -rf ~/.claude/skills/img-optimize
```

## License

MIT
