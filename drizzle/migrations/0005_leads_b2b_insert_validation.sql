DROP POLICY IF EXISTS "Anyone can submit B2B leads" ON public.leads_b2b;
CREATE POLICY "Anyone can submit valid B2B leads" ON public.leads_b2b
FOR INSERT TO anon, authenticated
WITH CHECK (
  sent_to_whatsapp = false
  AND char_length(btrim(nome)) BETWEEN 2 AND 150
  AND char_length(email) BETWEEN 5 AND 255 AND email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'
  AND char_length(telefone) BETWEEN 8 AND 30
  AND char_length(volume_interesse) BETWEEN 1 AND 100
  AND char_length(regexp_replace(cnpj, '\D', '', 'g')) = 14
  AND char_length(regexp_replace(cep, '\D', '', 'g')) = 8
  AND char_length(endereco_completo) BETWEEN 5 AND 500
  AND (observacoes IS NULL OR char_length(observacoes) <= 2000)
);