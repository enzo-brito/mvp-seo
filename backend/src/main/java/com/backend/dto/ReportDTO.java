package com.backend.dto;

public record ReportDTO(
    String nomeEmpresa,
    double notaGeral,
    String posicaoGoogleMaps,
    AvaliacoesDTO avaliacoes,
    String ultimaPostagem,
    CompetitorDTO concorrentePrincipal,
    String mensagemAlerta
) {}
