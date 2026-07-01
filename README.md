# Analisi di mercato: spesa in autovetture

Studio di regressione lineare multipla sull'importo speso per l'acquisto di un'automobile, in funzione di caratteristiche demografiche e socioeconomiche di un campione di consumatori.

**Autore:** Antonio Fortunato  
**Corso:** CLEC/M — Anno accademico 2023/2024

---

## Contesto e obiettivo

L'acquisto di un'automobile è una decisione finanziaria rilevante. Comprendere quali fattori influenzano l'importo speso può supportare strategie di marketing, promozioni mirate e analisi di mercato.

Lo studio ha l'obiettivo di:

1. Esplorare il dataset con tecniche di **analisi esplorativa dei dati (EDA)**
2. Costruire un **modello di regressione lineare multipla** con le variabili più significative
3. Verificare il rispetto delle **ipotesi classiche** del modello lineare

---

## Dataset

I dati provengono da [Car purchasing data](https://www.kaggle.com/datasets/dev0914sharma/car-purchasing-model) (Kaggle). Nel repository è incluso il sottocampione `carrd.csv` (500 osservazioni, separatore `;`).

| Variabile | Tipo | Descrizione |
|-----------|------|-------------|
| `Age` | Numerica | Età del cliente (anni) |
| `Gender` | Categorica | Sesso (0 = Maschio, 1 = Femmina) |
| `Annual.Salary` | Numerica | Salario annuo |
| `Net.Worth` | Numerica | Patrimonio netto |
| `Credit.Card.Debt` | Numerica | Debito su carta di credito |
| `Car.Purchase.Amount` | Numerica | **Variabile dipendente** — importo speso per l'auto |

### Statistiche descrittive principali

| Variabile | Min | Mediana | Media | Max |
|-----------|-----|---------|-------|-----|
| Age | 20 | 46 | 46,2 | 70 |
| Annual.Salary | 20.000 | 62.916 | 62.127 | 100.000 |
| Credit.Card.Debt | 100 | 9.655 | 9.608 | 20.000 |
| Net.Worth | 20.000 | 426.750 | 431.476 | 1.000.000 |
| Car.Purchase.Amount | 9.000 | 43.998 | 44.210 | 80.000 |

Il campione presenta una distribuzione equilibrata per genere (247 maschi, 253 femmine) e nessun valore mancante.

---

## Metodologia

L'analisi è implementata in [`analysis.R`](analysis.R) e segue questi passaggi:

### 1. Preparazione dei dati

- Caricamento di `carrd.csv`
- Trasformazione di `Gender` in variabile dummy (`gender_factor`: Male / Female)

### 2. Analisi esplorativa (EDA)

- Istogrammi delle variabili numeriche
- Bar plot per la distribuzione del genere
- Matrice di correlazione e heatmap (`ggcorrplot`)
- Scatterplot e matrice di dispersione (`GGally`)

### 3. Regressione lineare

| Modello | Specificazione |
|---------|----------------|
| `OLS` | Solo intercetta |
| `OLS1`–`OLS5` | Regressioni bivariate (una variabile alla volta) |
| `OLS_Multiple` | Modello completo con tutte le variabili |
| `both` | Modello selezionato con **stepwise bidirezionale** (criterio AIC) |

### 4. Diagnostica del modello

- **VIF** — verifica multicollinearità (`car`)
- **Test F parziale** — confronto tra modelli annidati
- **Jarque-Bera** — normalità dei residui (`tseries`)
- **Breusch-Pagan / Koenker** — omoschedasticità (`lmtest`)
- **Durbin-Watson** — indipendenza dei residui
- **Grafici diagnostici** — residui vs fitted, Q-Q plot, scale-location, leverage

---

## Risultati principali

### Correlazioni

Le variabili esplicative risultano **poco correlate tra loro** (assenza di multicollinearità; tutti i VIF ≈ 1).

La variabile dipendente `Car.Purchase.Amount` mostra correlazioni positive con:

| Variabile | Correlazione con Y |
|-----------|-------------------|
| Age | 0,63 |
| Annual.Salary | 0,62 |
| Net.Worth | 0,49 |
| Credit.Card.Debt | 0,03 (trascurabile) |

### Regressioni bivariate

Dai modelli OLS semplici emergono relazioni positive tra spesa e **età**, **stipendio** e **patrimonio netto**. **Debito carta di credito** e **genere** hanno effetto molto debole in analisi univariata.

### Modello multiplo completo (`OLS_Multiple`)

```
Car.Purchase.Amount = −42.090 + 839,9·Age + 0,562·Annual.Salary
                      + 0,0056·Credit.Card.Debt + 0,029·Net.Worth
                      + 25,2·gender_factorFemale + ε
```

| Metrica | Valore |
|---------|--------|
| R² | 0,9995 |
| RSE | 241,7 |
| F-statistic | 1,98 × 10⁵ (p < 2,2e-16) |

**Coefficienti significativi (p < 0,001):** Age, Annual.Salary, Net.Worth  
**Marginalmente significativo:** Credit.Card.Debt (p = 0,074)  
**Non significativo:** gender_factorFemale (p = 0,247)

### Modello finale — stepwise (`both`)

La selezione stepwise bidirezionale (AIC) **esclude il genere** e mantiene:

```
Car.Purchase.Amount = −42.070 + 839,8·Age + 0,562·Annual.Salary
                      + 0,029·Net.Worth + 0,0056·Credit.Card.Debt + ε
```

| Metrica | Valore |
|---------|--------|
| R² / R² aggiustato | 0,9995 |
| RSE | 241,8 |
| AIC | 5.493 (inferiore al modello completo: 5.494) |

Il test F parziale conferma che l'aggiunta di stipendio, patrimonio, debito e genere al modello con sola età migliora significativamente l'adattamento (F = 148.322, p < 2,2e-16).

### Verifica delle ipotesi del modello lineare

| Test | Risultato | Interpretazione |
|------|-----------|-----------------|
| VIF | Tutti ≈ 1 | Nessuna multicollinearità |
| Jarque-Bera | p = 6,3e-07 | Residui **non** normali |
| Breusch-Pagan | p = 0,61 | Omoschedasticità rispettata |
| Koenker (robusto) | p = 0,17 | Nessuna eteroschedasticità evidente |
| Durbin-Watson | DW = 1,96, p = 0,65 | Residui indipendenti |

I grafici diagnostici confermano un buon adattamento complessivo, con lievi deviazioni dalla normalità nelle code e alcuni punti influenti (leverage).

---

## Conclusioni

Il modello di regressione lineare spiega in modo eccellente la variabilità della spesa in autovetture (**R² ≈ 99,95%**). I principali driver sono:

- **Età** — ogni anno aggiuntivo è associato a circa **+840 $** di spesa
- **Stipendio annuo** — ogni dollaro in più di salario corrisponde a circa **+0,56 $** di spesa
- **Patrimonio netto** — effetto positivo ma più contenuto (**+0,029 $** per unità)

Il **genere** non risulta statisticamente significativo nel modello multivariato. Il **debito su carta di credito** ha effetto debole e solo marginalmente significativo.

Il modello soddisfa le ipotesi di **omoschedasticità** e **indipendenza** dei residui, ma **non** quella di **normalità** (Jarque-Bera). Nonostante ciò, fornisce una base solida per interpretare le relazioni tra profilo socioeconomico e spesa per l'acquisto di un'auto.

---

## Requisiti e esecuzione

### Pacchetti R

```r
install.packages(c(
  "ggplot2", "gridExtra", "ggcorrplot", "GGally",
  "car", "lmtest", "tseries"
))
```

### Avvio dell'analisi

```bash
# Clona il repository e posizionati nella cartella del progetto
cd statistical_reg
```

Apri `analysis.R` in RStudio (o esegui da terminale):

```bash
Rscript analysis.R
```

> **Nota:** aggiorna il percorso del file CSV nella prima riga di `analysis.R` se necessario, oppure esegui lo script dalla directory del progetto.

---

## Struttura del repository

```
statistical_reg/
├── README.md       # Documentazione del progetto
├── analysis.R      # Script completo dell'analisi
└── carrd.csv       # Dataset (sottocampione)
```

---

## Riferimenti

- Dataset: [Car purchasing data — Kaggle](https://www.kaggle.com/datasets/dev0914sharma/car-purchasing-model)
- Tesina completa: *Modello lineare di regressione multiplo riguardante l'importo speso in autovetture* — Antonio Fortunato, matr. 3241439

---

## Licenza

Progetto accademico. Per l'utilizzo del dataset fare riferimento alle condizioni indicate su Kaggle.
