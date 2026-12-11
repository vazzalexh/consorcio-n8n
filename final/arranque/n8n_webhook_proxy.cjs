'use strict';
// Borrador: no instalar hasta verificar IDs y rutas reales de formularios y esperas en n8n.
const http = require('node:http');
const os = require('node:os');
const path = require('node:path');
const fs = require('node:fs');
const { DatabaseSync } = require('node:sqlite');
const db = new DatabaseSync(path.join(os.homedir(), '.n8n', 'database.sqlite'), { readOnly: true });
const formPaths = new Set(['/form/consorcio-08f-visita','/form/consorcio-08f-trabajo','/form/consorcio-08f-presupuesto','/form/consorcio-08g-aviso','/form/consorcio-08g-reporte','/form/consorcio-08g-traspaso']);
// IDs propuestos: deben coincidir con los workflows que se publiquen.
const allowedWaitingWorkflows = new Set(['WF00000000000009','WF00000000000007']);
function isAllowed(method, rawPath, pathname, lookup) {
  if (pathname !== rawPath) return false;
  if (method === 'POST' && rawPath === '/webhook/consorcio-manager') return true;
  if (method === 'GET' && rawPath === '/rest/oauth2-credential/callback') return true;
  const hook=rawPath.match(/^\/webhook-waiting\/(\d+)(?:\/[0-9a-fA-F-]{36})?\/?$/);
  if (['GET','POST','OPTIONS'].includes(method) && hook) return new Set(['WF00000000000011','WF00000000000007','WF00000000000013']).has(lookup(hook[1]));
  if (['GET','POST','OPTIONS'].includes(method) && formPaths.has(rawPath)) return true;
  const match = rawPath.match(/^\/form-waiting\/(\d+)(?:\/(?:[0-9a-fA-F-]{36}|n8n-execution-status))?\/?$/);
  if (['GET','POST','OPTIONS'].includes(method) && match) return allowedWaitingWorkflows.has(lookup(match[1]));
  return false;
}
function lookup(id) { try { return db.prepare('SELECT workflowId FROM execution_entity WHERE id=? AND deletedAt IS NULL').get(id)?.workflowId; } catch { return undefined; } }
function makeHandler(resolveWorkflow,upstreamPort,gate) {
 return (req,res)=>{let url;try{url=new URL(req.url,'http://localhost')}catch{res.writeHead(400).end();return}const rawPath=req.url.split('?',1)[0];if(!isAllowed(req.method,rawPath,url.pathname,resolveWorkflow)){res.writeHead(404).end('Not found');return}const ingress=rawPath==='/webhook/consorcio-manager'||formPaths.has(rawPath)||rawPath.startsWith('/webhook-waiting/')||rawPath.startsWith('/form-waiting/');if(ingress&&fs.existsSync(gate)){res.writeHead(503,{'Retry-After':'60'}).end('Temporarily unavailable');return}const headers={...req.headers,host:'127.0.0.1:'+upstreamPort};delete headers['x-forwarded-host'];delete headers['x-forwarded-proto'];delete headers['x-forwarded-for'];const upstream=http.request({hostname:'127.0.0.1',port:upstreamPort,method:req.method,path:req.url,headers},response=>{res.writeHead(response.statusCode,response.headers);response.pipe(res)});upstream.on('error',()=>{if(!res.headersSent)res.writeHead(502);res.end('n8n unavailable')});req.pipe(upstream)};
}
if (require.main === module) {
 const gate=path.join(os.homedir(),'ConsorcioIA','corte_ingreso.lock');
 const server=http.createServer(makeHandler(lookup,5678,gate));server.listen(18765,'127.0.0.1',()=>console.log('Proxy de webhooks en 127.0.0.1:18765'));
}
module.exports={isAllowed,makeHandler};
