const fs = require('fs');
const path = require('path');

const postmanFile = path.join(__dirname, 'HRMS API Collection Copy.postman_collection.json');
const outputFile = path.join(__dirname, 'API_REQUIREMENTS.md');

const data = JSON.parse(fs.readFileSync(postmanFile, 'utf8'));

let markdown = '# HRMS API Requirements\n\n';

function processItem(item, folderName = '') {
  if (item.item) {
    // It's a folder
    markdown += `## ${folderName ? folderName + ' > ' : ''}${item.name}\n\n`;
    item.item.forEach(subItem => processItem(subItem, item.name));
  } else {
    // It's a request
    markdown += `### ${item.name}\n`;
    const req = item.request;
    if (req) {
      markdown += `- **Endpoint**: \`${req.url.raw.replace(/\{\{baseUrl\}\}/g, '')}\`\n`;
      markdown += `- **Method**: \`${req.method}\`\n`;
      if (req.header && req.header.length > 0) {
        markdown += `- **Headers**: ${req.header.map(h => h.key).join(', ')}\n`;
      }
      if (req.body && req.body.raw) {
        markdown += `- **Payload**:\n\`\`\`json\n${req.body.raw}\n\`\`\`\n`;
      }
    }
    markdown += '\n';
  }
}

data.item.forEach(item => processItem(item));

fs.writeFileSync(outputFile, markdown);
console.log('API_REQUIREMENTS.md generated successfully.');
