const fs=require('fs'),path=require('path'),vm=require('vm');
const catalog=vm.runInNewContext(fs.readFileSync('dist/catalog.js','utf8')+';catalog');
const selectedCategory=process.argv[2]||'';
if(selectedCategory&&!['local','international'].includes(selectedCategory))throw Error('Unknown category');
fs.mkdirSync('publish-site/thumbs',{recursive:true});fs.mkdirSync('assets',{recursive:true});
for(const file of ['index.html','style.css','app.js'])fs.copyFileSync('dist/'+file,'publish-site/'+file);
for(const file of ['favicon.svg','favicon.ico','favicon-32.png','site-icon.png','apple-touch-icon.png'])if(fs.existsSync('dist/'+file))fs.copyFileSync('dist/'+file,'publish-site/'+file);
function copyUpdated(source,target){if(fs.existsSync(target)){const a=fs.statSync(source),b=fs.statSync(target);if(a.size===b.size){const hash=p=>require('crypto').createHash('sha256').update(fs.readFileSync(p)).digest('hex');if(hash(source)===hash(target))return;}}fs.copyFileSync(source,target);}
const hosted=catalog.map(item=>{const name=path.basename(item.file);if(!selectedCategory||item.category===selectedCategory){copyUpdated('dist/'+item.file,'assets/'+name);copyUpdated('dist/'+item.thumb,'publish-site/'+item.thumb);}return {...item,file:'https://raw.githubusercontent.com/l-xi4nggg/loda-recruitment-gallery/main/assets/'+name+(item.revision?'?v='+item.revision:'')}});
fs.writeFileSync('publish-site/catalog.js','const catalog='+JSON.stringify(hosted)+';');
fs.writeFileSync('publish-site/.nojekyll','');
console.log('Prepared '+hosted.length+' original images and thumbnails for GitHub.');
