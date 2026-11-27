import {execFileSync} from 'node:child_process';
import {createHmac,randomBytes} from 'node:crypto';
import {mkdirSync,writeFileSync,readFileSync,existsSync} from 'node:fs';
// Operator-only local export, never a public HTTP endpoint.
const dir='ml/data/private'; mkdirSync(dir,{recursive:true});
const keyFile=dir+'/pseudonym-key';
if(!existsSync(keyFile))writeFileSync(keyFile,randomBytes(32),{mode:0o600});
const key=readFileSync(keyFile), pseudonym=s=>createHmac('sha256',key).update(s).digest('hex');
const sql=`SELECT COALESCE(json_agg(row_to_json(q)),'[]'::json) FROM (
SELECT r.id::text,r.reviewer_id::text AS reviewer,r.reviewed_id::text AS candidate,r.rating,
c.snapshot_at AS "snapshotAt",r.created_at AS "observedAt",
CASE WHEN r.reviewer_id=c.requester_id THEN c.requester_snapshot ELSE c.recipient_snapshot END::json AS "requesterProfile",
CASE WHEN r.reviewer_id=c.requester_id THEN c.recipient_snapshot ELSE c.requester_snapshot END::json AS "candidateProfile"
FROM reviews r JOIN connection_requests c ON c.id=r.connection_id
JOIN user_settings a ON a.user_id=r.reviewer_id JOIN user_settings b ON b.user_id=r.reviewed_id
JOIN user_accounts ua ON ua.id=r.reviewer_id JOIN user_accounts ub ON ub.id=r.reviewed_id
WHERE a.learning_consent AND b.learning_consent AND c.snapshot_at<r.created_at
AND c.requester_snapshot IS NOT NULL AND c.recipient_snapshot IS NOT NULL
AND ua.email NOT LIKE '%.invalid' AND ub.email NOT LIKE '%.invalid'
AND NOT EXISTS (SELECT 1 FROM user_blocks x WHERE (x.blocker_id=r.reviewer_id AND x.blocked_id=r.reviewed_id) OR (x.blocker_id=r.reviewed_id AND x.blocked_id=r.reviewer_id))
) q`;
const raw=execFileSync('docker',['compose','exec','-T','database','psql','-U','conecta','-d','conecta_plus','-Atc',sql],{encoding:'utf8'});
const rows=JSON.parse(raw).map(r=>({...r,id:pseudonym(r.id),reviewer:pseudonym(r.reviewer),candidate:pseudonym(r.candidate),snapshotAt:new Date(r.snapshotAt).toISOString(),observedAt:new Date(r.observedAt).toISOString(),origin:'real-user-feedback',consent:true}));
writeFileSync(dir+'/feedback.json',JSON.stringify(rows,null,2),{mode:0o600});
console.log(`${rows.length} avaliações autorizadas exportadas; nenhum nome, e-mail, comentário ou mensagem incluído.`);
