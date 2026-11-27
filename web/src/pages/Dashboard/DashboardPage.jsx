import React,{useEffect,useState} from 'react';
import {Link} from 'react-router-dom';
import {Sparkles,ArrowRight,CheckCircle,MapPin} from 'lucide-react';
import {useAuth} from '../../context/AuthContext';
import api from '../../services/api';
import Card from '../../components/ui/Card';
import Button from '../../components/ui/Button';
export default function DashboardPage(){
 const {user}=useAuth();
 const [loading,setLoading]=useState(true);
 const [matches,setMatches]=useState([]),[notifications,setNotifications]=useState([]),[error,setError]=useState(''),[busy,setBusy]=useState(null),[feedback,setFeedback]=useState('');
 useEffect(()=>{let active=true;api.getRecommendations().then(x=>{if(active)setMatches(x);}).catch(e=>{if(active)setError(e.message);}).finally(()=>{if(active)setLoading(false);});api.getNotifications().then(x=>{if(active)setNotifications(x);}).catch(()=>{});return()=>{active=false;};},[]);
 const steps=[['Apresentação preenchida',Boolean(user?.bio)],['Pelo menos uma habilidade',Boolean((user?.skills||user?.skillsOffered)?.length)],['Pelo menos um interesse',Boolean(user?.interests?.length)],['Uma necessidade cadastrada',Boolean(user?.needs?.length)]];
 const progress=steps.filter(x=>x[1]).length*25;
 async function connect(p){setBusy(p.id);try{await api.sendRequest(p.id,'Olá! Gostaria de compartilhar experiências.');setFeedback('Solicitação enviada.');setMatches(list=>list.filter(x=>x.id!==p.id));}catch(e){setFeedback(e.message);}finally{setBusy(null);}}
 return <div className="home-columns"><div><h1 className="dashboard-greeting">Olá, {user?.name?.split(' ')[0] || 'bem-vindo(a)'}</h1><section className="welcome-banner"><div><h2>Toda experiência<br/>tem valor.</h2><p>Encontre pessoas que compartilham seus conhecimentos, habilidades e interesses, e construa novas conexões.</p><Link className="orange-action" to="/app/explorar">Explorar pessoas <ArrowRight size={20}/></Link></div></section>
 <div className="section-heading"><h2><Sparkles size={24}/> Afinidades para você</h2><Link to="/app/matches">Ver todas →</Link></div>
 <p className="muted">Sugestões baseadas nas habilidades, interesses e necessidades cadastrados.</p>
 {feedback&&<p role="status">{feedback}</p>}
 {loading?<Card><p role="status">Carregando recomendações...</p></Card>:error?<Card><p role="alert">{error}</p><Link to="/app/explorar">Explorar pessoas cadastradas</Link></Card>:matches.length?<div className="people-grid">{matches.slice(0,3).map(p=><Card key={p.id}><div className="person-heading">{p.avatar?<img src={p.avatar} alt=""/>:<span className="avatar-placeholder">{(p.name||'P')[0]}</span>}<div><h3>{p.name}</h3><p>{p.age} anos</p><small><MapPin size={13}/> {p.city}</small></div></div><div className="tags">{(p.skills||[]).slice(0,3).map(s=><span key={s}>{s}</span>)}</div><p>{p.compatibilityReason||p.bio}</p><Button fullWidth disabled={busy===p.id} onClick={()=>connect(p)}>Conectar</Button></Card>)}</div>:<Card><h3>Novas conexões começam com você</h3><p>Ainda não foram identificadas recomendações. Complete suas habilidades, interesses e necessidades.</p><Link to="/app/perfil">Completar meu perfil</Link></Card>}
 </div><aside className="home-side"><Card><h2>Seu progresso no Conecta+</h2><div className="progress-circle" style={{background:`conic-gradient(var(--color-primary) ${progress}%, var(--color-secondary-light) 0)`}}><strong>{progress}%</strong></div><ul className="profile-checklist">{steps.map(([label,done])=><li key={label}><CheckCircle size={20} color={done?'#008946':'#84918c'}/>{label}</li>)}</ul><Link to="/app/perfil">Editar perfil</Link></Card>
 <Card className="ai-tip"><h2>Dica Conecta+</h2><p>Conte o que você sabe e o que deseja aprender. Suas informações ajudam a encontrar trocas relevantes.</p></Card>
 <Card><div className="section-heading"><h2>Notificações recentes</h2><Link to="/app/notificacoes">Ver todas</Link></div>{notifications.length?notifications.slice(0,3).map(n=><p className="notification-row" key={n.id}>{n.message||n.description||n.title}</p>):<p>Você ainda não tem notificações.</p>}</Card></aside></div>;
}
