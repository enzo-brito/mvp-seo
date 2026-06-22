-- =============================================================================
-- Seed de desenvolvimento — LocalSEO Action MVP
--
-- Cria 1 workspace (plano Pro), 3 locations e 11 actions (mix de status/prioridade).
-- UUIDs fixos facilitam testes locais e links com ?location=uuid
--
-- Após rodar migrations + seed, associe seu usuário de teste:
--
--   INSERT INTO public.workspace_users (workspace_id, user_id, role)
--   VALUES (
--     'a1111111-1111-4111-8111-111111111111',
--     '<seu-auth-user-uuid>',
--     'owner'
--   );
-- =============================================================================

INSERT INTO public.workspaces (id, name, plan, created_at)
VALUES (
  'a1111111-1111-4111-8111-111111111111',
  'Agência Beta Demo',
  'pro',
  now() - INTERVAL '30 days'
);

INSERT INTO public.locations (
  id, workspace_id, gbp_name, address, status, health_score, created_at
) VALUES
  (
    'b1111111-1111-4111-8111-111111111111',
    'a1111111-1111-4111-8111-111111111111',
    'Clínica Odonto Vila Mariana',
    'Rua Domingos de Morais, 1200 — Vila Mariana, São Paulo - SP',
    'active',
    55,
    now() - INTERVAL '25 days'
  ),
  (
    'b2222222-2222-4222-8222-222222222222',
    'a1111111-1111-4111-8111-111111111111',
    'Padaria Pão Quente Centro',
    'Av. Paulista, 500 — Bela Vista, São Paulo - SP',
    'pending_setup',
    100,
    now() - INTERVAL '10 days'
  ),
  (
    'b3333333-3333-4333-8333-333333333333',
    'a1111111-1111-4111-8111-111111111111',
    'Academia FitLife Pinheiros',
    'Rua Teodoro Sampaio, 800 — Pinheiros, São Paulo - SP',
    'disconnected',
    70,
    now() - INTERVAL '20 days'
  );

-- Location 1 — Clínica (dashboard principal com actions críticas)
INSERT INTO public.actions (
  id, location_id, priority, title, description, status, created_at, resolved_at
) VALUES
  (
    'c1111111-1111-4111-8111-111111111111',
    'b1111111-1111-4111-8111-111111111111',
    'CRITICAL',
    'Responder avaliações negativas pendentes',
    '3 avaliações de 1–2 estrelas sem resposta há mais de 7 dias. Respostas rápidas melhoram confiança e ranking local.',
    'PENDING',
    now() - INTERVAL '8 days',
    NULL
  ),
  (
    'c1111111-1111-4111-8111-111111111112',
    'b1111111-1111-4111-8111-111111111111',
    'CRITICAL',
    'Horário de funcionamento desatualizado',
    'O perfil indica abertura aos domingos, mas a clínica fechou aos domingos em janeiro. Corrija para evitar reclamações.',
    'PENDING',
    now() - INTERVAL '6 days',
    NULL
  ),
  (
    'c1111111-1111-4111-8111-111111111113',
    'b1111111-1111-4111-8111-111111111111',
    'WARNING',
    'Adicionar fotos recentes do consultório',
    'Perfil com apenas 2 fotos. Perfis com 10+ fotos recebem mais cliques no Maps.',
    'PENDING',
    now() - INTERVAL '5 days',
    NULL
  ),
  (
    'c1111111-1111-4111-8111-111111111114',
    'b1111111-1111-4111-8111-111111111111',
    'WARNING',
    'Completar descrição do negócio',
    'A descrição tem menos de 200 caracteres e não menciona implantes ou ortodontia.',
    'PENDING',
    now() - INTERVAL '4 days',
    NULL
  ),
  (
    'c1111111-1111-4111-8111-111111111115',
    'b1111111-1111-4111-8111-111111111111',
    'INFO',
    'Publicar post sobre promoção de clareamento',
    'Último post há 45 dias. Posts semanais sinalizam perfil ativo para o Google.',
    'PENDING',
    now() - INTERVAL '2 days',
    NULL
  ),
  (
    'c1111111-1111-4111-8111-111111111116',
    'b1111111-1111-4111-8111-111111111111',
    'INFO',
    'Verificar categoria secundária',
    'Considere adicionar "Dentista cosmético" como categoria secundária.',
    'RESOLVED',
    now() - INTERVAL '15 days',
    now() - INTERVAL '10 days'
  );

-- Location 2 — Padaria (poucas actions, perfil em setup)
INSERT INTO public.actions (
  id, location_id, priority, title, description, status, created_at, resolved_at
) VALUES
  (
    'c2222222-2222-4222-8222-222222222222',
    'b2222222-2222-4222-8222-222222222222',
    'CRITICAL',
    'Conectar perfil do Google Business',
    'Local criado manualmente. Conecte o OAuth do Google na Etapa 5 para sincronizar dados.',
    'PENDING',
    now() - INTERVAL '3 days',
    NULL
  ),
  (
    'c2222222-2222-4222-8222-222222222223',
    'b2222222-2222-4222-8222-222222222222',
    'INFO',
    'Confirmar endereço e PIN no mapa',
    'Valide se o PIN está sobre a fachada correta da padaria.',
    'PENDING',
    now() - INTERVAL '1 day',
    NULL
  );

-- Location 3 — Academia (mix + histórico)
INSERT INTO public.actions (
  id, location_id, priority, title, description, status, created_at, resolved_at
) VALUES
  (
    'c3333333-3333-4333-8333-333333333333',
    'b3333333-3333-4333-8333-333333333333',
    'CRITICAL',
    'Reconectar conta Google — token expirado',
    'A sincronização falhou há 5 dias. Reautorize o acesso ao Google Business Profile.',
    'PENDING',
    now() - INTERVAL '5 days',
    NULL
  ),
  (
    'c3333333-3333-4333-8333-333333333334',
    'b3333333-3333-4333-8333-333333333333',
    'WARNING',
    'Atualizar link do WhatsApp',
    'O link atual redireciona para número inativo.',
    'PENDING',
    now() - INTERVAL '7 days',
    NULL
  ),
  (
    'c3333333-3333-4333-8333-333333333335',
    'b3333333-3333-4333-8333-333333333333',
    'INFO',
    'Adicionar atributos: estacionamento e wi-fi',
    'Atributos ajudam a aparecer em filtros do Maps.',
    'RESOLVED',
    now() - INTERVAL '12 days',
    now() - INTERVAL '8 days'
  );

-- Recalcula health_score com base nas actions pendentes (CRITICAL −15, WARNING −5)
UPDATE public.locations l
SET health_score = public.calculate_health_score(l.id)
WHERE l.workspace_id = 'a1111111-1111-4111-8111-111111111111';
