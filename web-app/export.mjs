import sharp from 'sharp';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const inputPath = join(__dirname, 'public', 'favicon.svg');
const outputPath = 'C:\\Users\\DELL XPS\\Desktop\\app-logo.png';

async function exportLogo() {
  try {
    await sharp(inputPath)
      .resize(512, 512)
      .png()
      .toFile(outputPath);
    console.log('Successfully exported logo to Desktop!');
  } catch (err) {
    console.error('Error exporting logo:', err);
  }
}

exportLogo();
