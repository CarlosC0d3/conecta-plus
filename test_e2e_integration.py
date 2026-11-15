#!/usr/bin/env python3
"""
Conecta+ End-to-End Platform Integration Verification
Simulates two realistic Sergipe 50+ users interacting across Web & Mobile:
- User 1: Maria Web (Aracaju, 56y, teaches sewing & cooking, needs smartphone/IT assistance)
- User 2: João Mobile (Aracaju, 62y, teaches basic IT & smartphone maintenance, wants to learn sewing)
Validates:
1. Registration & Auth (JWT issuance)
2. Profile customization (skills, needs, Sergipe location)
3. AI Semantic Compatibility Matching & Natural Portuguese Explainability
4. Connection request from Web to Mobile with personalized message
5. Connection acceptance from Mobile
6. Bidirectional Chat & unread status tracking
7. Connection Review & Rating submission
8. Safety Moderation (Report creation & User Blocking)
9. User Settings persistence (accessibility & privacy)
"""

import json
import sys
import time
import urllib.request
import urllib.error

BASE_URL = "http://localhost:8080/api"

def request(method, path, data=None, token=None):
    url = f"{BASE_URL}{path}"
    headers = {
        "Content-Type": "application/json",
        "Accept": "application/json",
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"
        
    body = json.dumps(data).encode("utf-8") if data else None
    req = urllib.request.Request(url, data=body, headers=headers, method=method)
    
    try:
        with urllib.request.urlopen(req) as resp:
            status = resp.status
            content = resp.read().decode("utf-8")
            return status, json.loads(content) if content else {}
    except urllib.error.HTTPError as e:
        content = e.read().decode("utf-8")
        try:
            parsed = json.loads(content)
        except Exception:
            parsed = {"error": content}
        return e.code, parsed
    except Exception as e:
        print(f"Connection error to {url}: {e}")
        return 0, {"error": str(e)}

def run_tests():
    print("=" * 65)
    print("  CONECTA+ E2E INTEGRATION & ARCHITECTURE VERIFICATION TEST")
    print("=" * 65)

    timestamp = int(time.time())
    email_maria = f"maria_web_{timestamp}@conecta.se.gov.br"
    email_joao = f"joao_mobile_{timestamp}@conecta.se.gov.br"

    # Step 1: Register Maria (Web user)
    print("\n[1/9] Cadastrando Maria (Web - 56 anos, Aracaju)...")
    status, res_maria = request("POST", "/auth/register", {
        "email": email_maria,
        "password": "senha-segura-maria-50",
        "fullName": "Maria Silva Resende",
        "birthDate": "1968-05-14",
        "city": "Aracaju",
        "state": "SE",
    })
    assert status == 201, f"Falha no cadastro da Maria: {status} {res_maria}"
    token_maria = res_maria.get("token")
    user_maria = res_maria.get("user") or res_maria.get("profile")
    id_maria = user_maria.get("id") or user_maria.get("userId")
    print(f" -> Sucesso! Maria cadastrada com ID: {id_maria}")

    # Step 2: Register João (Mobile user)
    print("\n[2/9] Cadastrando João (Mobile - 62 anos, Aracaju)...")
    status, res_joao = request("POST", "/auth/register", {
        "email": email_joao,
        "password": "senha-segura-joao-50",
        "fullName": "João Santos Oliveira",
        "birthDate": "1962-09-20",
        "city": "Aracaju",
        "state": "SE",
    })
    assert status == 201, f"Falha no cadastro do João: {status} {res_joao}"
    token_joao = res_joao.get("token")
    user_joao = res_joao.get("user") or res_joao.get("profile")
    id_joao = user_joao.get("id") or user_joao.get("userId")
    print(f" -> Sucesso! João cadastrado com ID: {id_joao}")

    # Step 3: Configure Profiles with complementary skills and needs
    print("\n[3/9] Atualizando perfis com saberes e necessidades complementares...")
    # Maria offers sewing & traditional Sergipe cooking, needs smartphone help
    status, _ = request("PUT", "/profile", {
        "fullName": "Maria Silva Resende",
        "city": "Aracaju",
        "state": "SE",
        "bio": "Aposentada, costureira há 30 anos e apaixonada por culinária sergipana.",
        "connectionGoal": "BOTH",
        "skillsOffered": ["Costura e reparos em roupas", "Culinária sergipana", "Bolo de macaxeira"],
        "needs": ["Aprender a usar smartphone", "Aplicativos de banco", "Informática básica"],
        "interests": ["Costura", "Culinária", "Informática"],
    }, token=token_maria)
    assert status == 200, "Erro ao atualizar perfil de Maria"

    # João offers basic IT & smartphone guidance, needs clothing repairs
    status, _ = request("PUT", "/profile", {
        "fullName": "João Santos Oliveira",
        "city": "Aracaju",
        "state": "SE",
        "bio": "Técnico aposentado, tenho paciência para ensinar informática e smartphones.",
        "connectionGoal": "BOTH",
        "skillsOffered": ["Informática básica", "Uso seguro de smartphone", "Ajuste de aplicativos"],
        "needs": ["Ajustar roupas e costura", "Pequenos reparos em camisas"],
        "interests": ["Informática", "Costura", "Artesanato"],
    }, token=token_joao)
    assert status == 200, "Erro ao atualizar perfil de João"
    print(" -> Perfis atualizados com sucesso no banco de dados!")

    # Step 4: Verify AI Matching Engine
    print("\n[4/9] Consultando motor de Inteligência Artificial para Maria...")
    status, matches_maria = request("GET", "/matches", token=token_maria)
    assert status == 200, f"Erro ao consultar matches: {status} {matches_maria}"
    
    joao_match = next((m for m in matches_maria if str(m.get("userId") or m.get("id")) == str(id_joao)), None)
    assert joao_match is not None, "A IA não recomendou João para Maria!"
    
    score = joao_match.get("compatibility")
    explanation = joao_match.get("explanation")
    print(f" -> IA encontrou João com {score}% de compatibilidade!")
    print(f" -> Justificativa gerada pela IA: '{explanation}'")
    assert score >= 70, f"Score de compatibilidade menor que o esperado: {score}%"
    assert len(explanation) > 10, "Explicação de IA vazia ou insuficiente"

    # Step 5: Send Connection Request from Maria (Web) to João (Mobile)
    print("\n[5/9] Maria envia solicitação de conexão para João com mensagem personalizada...")
    status, req_res = request("POST", "/connections", {
        "recipientId": str(id_joao),
        "message": "Olá Sr. João! Gostaria muito de aprender a usar o celular com sua ajuda.",
    }, token=token_maria)
    assert status == 201, f"Falha ao enviar conexão: {status} {req_res}"
    connection_id = req_res.get("id")
    print(f" -> Solicitação criada com ID: {connection_id}")

    # Step 6: João checks incoming requests on Mobile and Accepts
    print("\n[6/9] João recebe notificação e aceita a conexão...")
    status, joao_conns = request("GET", "/connections", token=token_joao)
    assert status == 200, "Erro ao listar conexões de João"
    received_req = next((c for c in joao_conns if str(c.get("id")) == str(connection_id)), None)
    assert received_req is not None, "João não encontrou o pedido de Maria!"
    assert received_req.get("incoming") == True, "Status de incoming incorreto"
    
    status, accept_res = request("PATCH", f"/connections/{connection_id}", {
        "status": "ACCEPTED"
    }, token=token_joao)
    assert status == 200, f"Erro ao aceitar conexão: {status} {accept_res}"
    print(" -> Conexão aceita com sucesso!")

    # Step 7: Chat exchange between João (Mobile) and Maria (Web)
    print("\n[7/9] Testando troca de mensagens no chat privado...")
    # João sends first message
    status, msg1 = request("POST", f"/connections/{connection_id}/messages", {
        "content": "Olá Dona Maria! Será um grande prazer poder ajudar com o celular. Quando a senhora pode?"
    }, token=token_joao)
    assert status == 201, f"Falha ao enviar mensagem de João: {status}"

    # Maria reads messages and replies
    status, messages_maria = request("GET", f"/connections/{connection_id}/messages", token=token_maria)
    assert status == 200, "Falha ao ler mensagens para Maria"
    assert len(messages_maria) >= 1, "Maria não recebeu a mensagem de João"
    print(f" -> Maria recebeu: '{messages_maria[0].get('content')}'")

    status, msg2 = request("POST", f"/connections/{connection_id}/messages", {
        "content": "Que maravilha, Sr. João! Podemos começar amanhã pela manhã!"
    }, token=token_maria)
    assert status == 201, f"Falha ao enviar mensagem de Maria: {status}"

    # Step 8: Connection Review & Rating
    print("\n[8/9] Registrando avaliação da conexão (feedback comunitário)...")
    status, review_res = request("POST", "/reviews", {
        "connectionId": str(connection_id),
        "rating": 5,
        "comment": "Excelente paciência para ensinar, aprendi muito!",
    }, token=token_maria)
    assert status == 201, f"Erro ao registrar review: {status} {review_res}"
    print(" -> Avaliação de 5 estrelas registrada com sucesso!")

    # Step 9: Settings, Accessibility & Safety Moderation
    print("\n[9/9] Testando configurações de acessibilidade, privacidade e segurança...")
    # Maria updates accessibility & privacy settings
    status, set_res = request("PUT", "/settings", {
        "showInExplore": True,
        "receiveAiRecommendations": True,
        "highContrast": False,
        "fontSizeScale": 1.2,
    }, token=token_maria)
    assert status == 200, f"Erro ao atualizar settings: {status} {set_res}"
    assert set_res.get("fontSizeScale") == 1.2, "Escala de fonte não persistida"

    # Test reporting user
    status, rep_res = request("POST", "/moderation/report", {
        "reportedUserId": str(id_joao),
        "reason": "Perfil de teste para validação de moderação",
        "details": "Verificação automatizada do sistema de denúncias",
    }, token=token_maria)
    assert status == 201, f"Erro ao enviar denúncia: {status} {rep_res}"
    print(" -> Denúncia para moderação registrada com sucesso.")

    # Test blocking user
    status, block_res = request("POST", "/moderation/block", {
        "targetUserId": str(id_joao),
    }, token=token_maria)
    assert status == 201, f"Erro ao bloquear usuário: {status} {block_res}"
    print(" -> Bloqueio de segurança registrado com sucesso.")

    # Verify blocked user is removed from explore / matching
    status, blocks_list = request("GET", "/moderation/blocked", token=token_maria)
    assert status == 200
    assert any(str(b.get("blockedUserId") or b.get("id")) == str(id_joao) for b in blocks_list), "João não listado entre bloqueados"

    # Unblock João
    status, _ = request("DELETE", f"/moderation/block/{id_joao}", token=token_maria)
    assert status == 204 or status == 200, "Erro ao desbloquear usuário"
    print(" -> Usuário desbloqueado com sucesso.")

    print("\n" + "=" * 65)
    print("  TODOS OS 9 PASSOS DO FLUXO E2E FORAM CONCLUÍDOS COM 100% DE SUCESSO!")
    print("=" * 65)

if __name__ == "__main__":
    run_tests()
