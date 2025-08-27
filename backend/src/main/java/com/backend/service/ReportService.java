package com.backend.service;


import com.backend.dto.AvaliacoesDTO;
import com.backend.dto.CompetitorDTO;
import com.backend.dto.ReportDTO;
import jakarta.enterprise.context.ApplicationScoped;
import java.text.DecimalFormat;
import java.util.Random;

@ApplicationScoped
public class ReportService {

    private final Random random = new Random();
    private final DecimalFormat df = new DecimalFormat("#.#");

    public ReportDTO generateMockReport(String companyName) {
        // Se o nome for o do nosso exemplo, retorna os dados fixos do plano
        if (companyName.toLowerCase().contains("sol e mar")) {
            return new ReportDTO(
                "Pousada Sol e Mar",
                5.2,
                "9º lugar",
                new AvaliacoesDTO(3.4, 112),
                "8 meses atrás",
                new CompetitorDTO("Pousada Beira-Mar", "3º lugar", 8.2),
                "Você está perdendo clientes para concorrentes mais bem ranqueados."
            );
        }

        // Para qualquer outro nome, gera dados aleatórios para demonstração
        double notaGeral = Double.parseDouble(df.format(3.0 + (9.5 - 3.0) * random.nextDouble()).replace(',', '.'));
        int posicao = 1 + random.nextInt(20);
        double notaAvaliacao = Double.parseDouble(df.format(3.0 + (5.0 - 3.0) * random.nextDouble()).replace(',', '.'));
        int totalAvaliacoes = 50 + random.nextInt(450);
        int mesesUltimaPostagem = 1 + random.nextInt(12);

        String mensagem = notaGeral < 6.5
            ? "Sua presença online precisa de atenção urgente!"
            : "Você está no caminho certo, mas pode melhorar ainda mais!";

        return new ReportDTO(
            companyName,
            notaGeral,
            posicao + "º lugar",
            new AvaliacoesDTO(notaAvaliacao, totalAvaliacoes),
            mesesUltimaPostagem + " meses atrás",
            new CompetitorDTO("Concorrente Principal Ltda", (posicao > 1 ? posicao - 1 : 1) + "º lugar", Double.parseDouble(df.format(notaGeral + 0.5).replace(',', '.'))),
            mensagem
        );
    }
}
