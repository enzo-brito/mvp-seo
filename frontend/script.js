// Aguarda o conteúdo da página ser totalmente carregado

document.addEventListener('DOMContentLoaded', () => {


    // --- LÓGICA DA PÁGINA INICIAL (index.html) ---

    const analyzeBtn = document.getElementById('analyze-btn');

    const companyNameInput = document.getElementById('company-name-input');



    if (analyzeBtn) {

        analyzeBtn.addEventListener('click', () => {

            const companyName = companyNameInput.value.trim();

            if (companyName) {

                // Redireciona para a página de relatório, passando o nome da empresa na URL

                window.location.href = `relatorio.html?empresa=${encodeURIComponent(companyName)}`;

            } else {

                alert('Por favor, digite o nome de uma empresa.');

            }

        });

    }



    // --- LÓGICA DA PÁGINA DE RELATÓRIO (relatorio.html) ---

    const reportContainer = document.getElementById('report-container');



    if (reportContainer) {

        const params = new URLSearchParams(window.location.search);

        const companyName = params.get('empresa');



        if (companyName) {

            fetchReportData(companyName);

        } else {

            // Se não houver nome de empresa, mostra um erro ou redireciona

            document.getElementById('loader').textContent = 'Nome da empresa não fornecido.';

        }

    }

});



// Função para buscar os dados do relatório no backend

async function fetchReportData(companyName) {

    const loader = document.getElementById('loader');

    const reportContainer = document.getElementById('report-container');

    const errorContainer = document.getElementById('error-container');



    // Mostra o loader e esconde os outros containers

    loader.classList.remove('hidden');

    reportContainer.classList.add('hidden');

    errorContainer.classList.add('hidden');



    try {

        // A chamada mágica para a nossa API Quarkus

        const response = await fetch(`http://localhost:8080/report?empresa=${encodeURIComponent(companyName)}`);


        if (!response.ok) {

            throw new Error('A resposta da rede não foi ok.');

        }



        const data = await response.json();

        displayReport(data);



    } catch (error) {

        console.error('Erro ao buscar relatório:', error);

        loader.classList.add('hidden');

        errorContainer.classList.remove('hidden');

    }

}



// Função para popular a página com os dados recebidos da API

function displayReport(data) {

    document.getElementById('report-company-name').textContent = data.nomeEmpresa;


    const scoreSpan = document.getElementById('report-score');

    scoreSpan.textContent = data.notaGeral.toString().replace('.', ',');


    // Remove classes de cor antigas e adiciona a nova

    scoreSpan.classList.remove('score-bad', 'score-ok', 'score-good');

    if (data.notaGeral < 6) {

        scoreSpan.classList.add('score-bad');

    } else if (data.notaGeral < 8) {

        scoreSpan.classList.add('score-ok');

    } else {

        scoreSpan.classList.add('score-good');

    }



    document.getElementById('report-position').textContent = data.posicaoGoogleMaps;

    document.getElementById('report-rating').textContent = `⭐ ${data.avaliacoes.nota.toString().replace('.', ',')} (${data.avaliacoes.total} avaliações)`;

    document.getElementById('report-last-post').textContent = data.ultimaPostagem;



    document.getElementById('competitor-name').textContent = data.concorrentePrincipal.nome;

    document.getElementById('competitor-position').textContent = data.concorrentePrincipal.posicao;

    document.getElementById('competitor-score').textContent = data.concorrentePrincipal.nota.toString().replace('.', ',');


    document.getElementById('report-alert').textContent = data.mensagemAlerta;



    // Configura o link do WhatsApp

    const whatsAppBtn = document.getElementById('whatsapp-btn');

    const seuNumero = '5586999999999'; // <-- IMPORTANTE: COLOQUE SEU NÚMERO AQUI

    const mensagem = `Oi, vi meu relatório para "${data.nomeEmpresa}" no RankBolt e quero ajuda para melhorar minha posição no Google.`;

    whatsAppBtn.href = `https://wa.me/${seuNumero}?text=${encodeURIComponent(mensagem)}`;



    // Mostra o container do relatório e esconde o loader

    document.getElementById('loader').classList.add('hidden');

    document.getElementById('report-container').classList.remove('hidden');

}
