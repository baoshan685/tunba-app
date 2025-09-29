#!/usr/bin/env node
// 生成纯色PNG分类图标（无依赖）
import fs from 'fs';
import path from 'path';
import zlib from 'zlib';

function crc32(buf) {
  let c = ~0;
  for (let i = 0; i < buf.length; i++) {
    c ^= buf[i];
    for (let k = 0; k < 8; k++) {
      c = (c >>> 1) ^ (0xEDB88320 & -(c & 1));
    }
  }
  return ~c >>> 0;
}

function chunk(type, data) {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length, 0);
  const typeBuf = Buffer.from(type, 'ascii');
  const crcBuf = Buffer.alloc(4);
  const crc = crc32(Buffer.concat([typeBuf, data]));
  crcBuf.writeUInt32BE(crc, 0);
  return Buffer.concat([len, typeBuf, data, crcBuf]);
}

function hexToRgba(hex) {
  const h = hex.replace('#', '');
  const bigint = parseInt(h, 16);
  let r, g, b;
  if (h.length === 6) {
    r = (bigint >> 16) & 255;
    g = (bigint >> 8) & 255;
    b = bigint & 255;
    return [r, g, b, 255];
  }
  throw new Error('Unsupported hex: ' + hex);
}

function createSolidPng(width, height, hexColor) {
  const [r, g, b, a] = hexToRgba(hexColor);
  const rowLen = 1 + width * 4; // filter byte + RGBA per pixel
  const raw = Buffer.alloc(rowLen * height);
  for (let y = 0; y < height; y++) {
    const rowStart = y * rowLen;
    raw[rowStart] = 0; // filter type 0
    for (let x = 0; x < width; x++) {
      const i = rowStart + 1 + x * 4;
      raw[i] = r;
      raw[i + 1] = g;
      raw[i + 2] = b;
      raw[i + 3] = a;
    }
  }
  const idat = zlib.deflateSync(raw);

  const pngSig = Buffer.from([137,80,78,71,13,10,26,10]);
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(width, 0);
  ihdr.writeUInt32BE(height, 4);
  ihdr[8] = 8;  // bit depth
  ihdr[9] = 6;  // color type RGBA
  ihdr[10] = 0; // compression
  ihdr[11] = 0; // filter
  ihdr[12] = 0; // interlace

  const png = Buffer.concat([
    pngSig,
    chunk('IHDR', ihdr),
    chunk('IDAT', idat),
    chunk('IEND', Buffer.alloc(0))
  ]);
  return png;
}

const outDir = path.resolve('entry/src/main/resources/base/media');
fs.mkdirSync(outDir, { recursive: true });

const size = 64; // 更清晰
const categories = {
  ic_category_food: '#F59E0B',
  ic_category_drink: '#22C55E',
  ic_category_snack: '#FB923C',
  ic_category_fruit: '#F43F5E',
  ic_category_vegetable: '#84CC16',
  ic_category_meat: '#F97316',
  ic_category_medicine: '#EF4444',
  ic_category_cosmetics: '#06B6D4',
  ic_category_cleaning: '#6366F1',
  ic_category_electronics: '#8B5CF6',
  ic_category_clothing: '#EC4899',
  ic_category_books: '#10B981',
  ic_category_daily_use: '#3B82F6',
  ic_category_other: '#6B7280',
  ic_category_paper: '#9CA3AF',
  ic_category_bath: '#60A5FA',
  ic_category_detergent: '#6366F1',
  ic_category_disinfectant: '#9333EA',
  ic_category_brush: '#A3A3A3',
  ic_category_pills: '#EF4444',
  ic_category_cream: '#06B6D4',
  ic_category_vitamin: '#10B981'
};

for (const [name, color] of Object.entries(categories)) {
  const buf = createSolidPng(size, size, color);
  const outPath = path.join(outDir, `${name}.png`);
  fs.writeFileSync(outPath, buf);
  console.log('Generated', outPath);
}

console.log('Done.');

