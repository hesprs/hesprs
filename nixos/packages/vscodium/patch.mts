const outDir = Bun.argv[2];
const cssPath = Bun.argv[3];

if (!outDir || !cssPath) throw new Error('Expected outDir and cssPath arguments');

console.log('Running VSCodium patches');
const workbenchHtmlPath = `${outDir}/lib/vscode/resources/app/out/vs/code/electron-browser/workbench/workbench.html`;
const productJsonPath = `${outDir}/lib/vscode/resources/app/product.json`;

const [htmlContent, cssContent, productData] = await Promise.all([
	Bun.file(workbenchHtmlPath).text(),
	Bun.file(cssPath).text(),
	Bun.file(productJsonPath).json(),
]);

productData.extensionsGallery = {
	serviceUrl: 'https://marketplace.visualstudio.com/_apis/public/gallery',
	controlUrl: 'https://main.vscode-cdn.net/extensions/marketplace.json',
	itemUrl: 'https://marketplace.visualstudio.com/items',
	cacheUrl: 'https://vscode.blob.core.windows.net/gallery/index',
};

if (!htmlContent.includes('</head>')) throw new Error('Expected </head> in workbench.html');
const patched = htmlContent.replace('</head>', `<style>${cssContent}</style></head>`);

await Promise.all([
	Bun.write(productJsonPath, JSON.stringify(productData, null, 2)),
	// Bun.write(workbenchHtmlPath, patched),
]);
