#!/usr/bin/env node

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const SKILLS_DIR = path.join(process.env.HOME, '.ai/skills');

function findSkillFiles() {
  try {
    const output = execSync(`fd -t f '^SKILL\\.md$' "${SKILLS_DIR}"`, {
      encoding: 'utf-8',
    });
    return output.trim().split('\n').filter(Boolean).sort();
  } catch (error) {
    console.error('錯誤: 無法找到 SKILL.md 檔案');
    process.exit(1);
  }
}

function extractFrontmatter(filePath) {
  const content = fs.readFileSync(filePath, 'utf-8');
  const lines = content.split('\n');

  let inFrontmatter = false;
  let name = '';
  let description = '';

  for (const line of lines) {
    if (line.trim() === '---') {
      if (!inFrontmatter) {
        inFrontmatter = true;
        continue;
      } else {
        // End of frontmatter
        break;
      }
    }

    if (inFrontmatter) {
      const nameMatch = line.match(/^name:\s*(.+)/);
      if (nameMatch) {
        name = nameMatch[1].trim();
      }

      const descMatch = line.match(/^description:\s*(.+)/);
      if (descMatch) {
        description = descMatch[1].trim();
      }
    }
  }

  return { name, description };
}

function generateMarkdown(skillFiles) {
  const lines = [
    '# Available Skills',
    '',
  ];

  for (const skillFile of skillFiles) {
    const { name, description } = extractFrontmatter(skillFile);
    const skillDir = path.dirname(skillFile);
    const relativePath = skillDir.replace(process.env.HOME, '~');

    if (name && description) {
      lines.push(`- ${name}`);
      lines.push(`    - description: ${description}`);
      lines.push(`    - path: \`${relativePath}\``);
    } else {
      console.error(`警告: ${skillFile} 缺少 name 或 description`);
    }
  }

  return lines.join('\n');
}

function main() {
  if (!fs.existsSync(SKILLS_DIR)) {
    console.error(`錯誤: Skills 目錄不存在: ${SKILLS_DIR}`);
    process.exit(1);
  }

  const skillFiles = findSkillFiles();

  if (skillFiles.length === 0) {
    console.error('警告: 未找到任何 SKILL.md 檔案');
    return;
  }

  const markdown = generateMarkdown(skillFiles);
  const outputPath = path.join(process.env.HOME, '.ai/SKILL_LIST.md');

  // Write to file
  fs.writeFileSync(outputPath, markdown, 'utf-8');
  console.log(`✓ Skill list 已生成: ${outputPath}`);

  // Also print to console if --print flag is provided
  if (process.argv.includes('--print')) {
    console.log('\n' + markdown);
  }
}

main();
