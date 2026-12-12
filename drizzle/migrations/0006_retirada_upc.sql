CREATE OR REPLACE FUNCTION public.registrar_retirada_item(_lead_id uuid, _produto text, _atendente text)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE nome_item text; limite integer; usado integer;
BEGIN
  nome_item := CASE _produto
    WHEN 'booster' THEN 'Combo Booster' WHEN 'etb' THEN 'ETB' WHEN 'fichario' THEN 'Fichário'
    WHEN 'triplo' THEN 'Triplo' WHEN 'minilatas' THEN 'Mini Latas' WHEN 'baralho' THEN 'Baralho de Batalha'
    WHEN 'boxditto' THEN 'Box Premium Ditto' WHEN 'minibb' THEN 'Mini BB (Reposição)'
    WHEN 'rayquaza' THEN 'Rayquaza' WHEN 'latas' THEN 'Latas' WHEN 'upc' THEN 'UPC'
    ELSE NULL END;
  IF nome_item IS NULL THEN RAISE EXCEPTION 'Produto inválido'; END IF;
  limite := CASE _produto WHEN 'triplo' THEN 2 WHEN 'minibb' THEN 5 WHEN 'rayquaza' THEN 5 WHEN 'latas' THEN 5 ELSE 1 END;
  SELECT COALESCE(SUM(quantidade),0) INTO usado FROM retiradas WHERE lead_id=_lead_id AND status='confirmada' AND produto=_produto;
  IF usado >= limite THEN RAISE EXCEPTION 'Limite: % por CPF', limite; END IF;
  INSERT INTO retiradas(lead_id, quantidade, atendente, produto) VALUES (_lead_id, 1, _atendente, _produto);
  RETURN limite - usado - 1;
END;
$$;