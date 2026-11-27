import React, {useState,useEffect} from 'react';
import {Link} from 'react-router-dom';
import api from '../../services/api';
import Card from '../../components/ui/Card';
import Button from '../../components/ui/Button';
export default function ConnectionsPage(){
 const [items,setItems]=useState([]),[error,setError]=useState(''),[loading,setLoading]=useState(true),[busy,setBusy]=useState(null);
 const load=()=>api.getConnections().then(setItems).catch(e=>setError(e.message)).finally(()=>setLoading(false));
 useEffect(()=>{load();},[]);
 async function act(id,action){setBusy(id);setError('');try{await action();await load();}catch(e){setError(e.message);}finally{setBusy(null);}}
 const labels={PENDING:'Solicitação pendente',ACCEPTED:'Conectados',REJECTED:'Recusada',CANCELLED:'Cancelada',DISCONNECTED:'Encerrada'};
 return <section><h1>Minhas conexões</h1><p>Gerencie os convites e as pessoas com quem você compartilha experiências.</p>
 {error&&<p role="alert">{error}</p>}{loading?<p role="status">Carregando conexões...</p>:!items.length?<Card><p>Você ainda não tem conexões. Encontre pessoas em Explorar.</p><Link to="/app/explorar">Explorar pessoas</Link></Card>:
 <div style={{display:'grid',gap:16,marginTop:24}}>{items.map(c=><Card key={c.id}><h2>{c.otherName}</h2><p>{c.otherCity} · {labels[c.status]}</p><p>{c.message}</p><div style={{display:'flex',gap:12,flexWrap:'wrap'}}>
 {c.status==='PENDING'&&c.incoming&&<><Button disabled={busy===c.id} onClick={()=>act(c.id,()=>api.acceptRequest(c.id))}>Aceitar</Button><Button variant="outline" disabled={busy===c.id} onClick={()=>act(c.id,()=>api.rejectRequest(c.id))}>Recusar</Button></>}
 {(c.status==='ACCEPTED'||(c.status==='PENDING'&&!c.incoming))&&<Button variant="outline" disabled={busy===c.id} onClick={()=>{if(window.confirm('Deseja encerrar esta conexão ou solicitação?'))act(c.id,()=>api.endConnection(c.id));}}>{c.status==='ACCEPTED'?'Desfazer conexão':'Cancelar solicitação'}</Button>}
 {c.status==='ACCEPTED'&&<Link to="/app/mensagens">Abrir mensagens</Link>}
 </div></Card>)}</div>}</section>;
}
