#Caricamento del dataset da file csv
carrd <- read.csv("~/Desktop/statistical_reg/carrd.csv", sep=";")
View(carrd)
dataset<-carrd
attach(dataset)

gender_factor<- factor(Gender, levels = c(0, 1), labels = c("Male", "Female"))
summary(gender_factor)
dataset$gender_factor<- gender_factor
dataset<- dataset[, -1]
head(dataset)
summary(dataset)
names(dataset)
#struttura dataset
str(dataset)

# Calculate summary statistics 
# Caricamento dei pacchetti necessari
library(ggplot2)
library(gridExtra)
attach(dataset)
# Creazione del Bar Plot per gender_factor
gender_plot <- ggplot(dataset, aes(x = gender_factor, fill = gender_factor)) +geom_bar(alpha = 0.7, color = "black") +labs(title = "Distribuzione di Gender Factor", x = "Gender", y = "Frequenza") +scale_fill_manual(values = c("blue", "pink")) +theme_minimal() +theme(plot.title = element_text(hjust = 0.5))

# Creazione degli Istogrammi per le variabili numeriche
numeric_plots <- lapply(names(s_selected), function(var) {
  ggplot(s_selected, aes_string(x = var)) +
    geom_histogram(binwidth = 30, fill = "blue", color = "black", alpha = 0.7) +
    labs(title = paste("Distribuzione di", var), x = var, y = "Frequenza") +
    theme_minimal() +
    theme(plot.title = element_text(hjust = 0.5))
})
# Combinazione dei grafici utilizzando gridExtra
all_plots <- c(list(gender_plot), numeric_plots)
do.call(grid.arrange, c(all_plots, ncol = 2))
# Calcolo della matrice di correlazione
attach(dataset)
s_selected <- dataset[, !(names(dataset) %in% c( "gender_factor"))]
cor(s_selected)
# Visualizzazione della matrice di correlazione con una heatmap
library(ggcorrplot)
correlation_matrix <- cor(s_selected)
ggcorrplot(correlation_matrix, lab = TRUE)
# Grafici di dispersione per visualizzare le relazioni tra variabili
plot(s_selected)
library(GGally)
ggpairs(s_selected)

summary(dataset)
#############
#REGRESSIONE#
#############
attach(dataset)

OLS<- lm(Car.Purchase.Amount~ 1.,data = dataset)
summary(OLS)

OLS1<- lm(Car.Purchase.Amount ~ Age, data = dataset)
summary(OLS1)
plot(Age,Car.Purchase.Amount,col="red")
abline(OLS1,lwd=3,col="blue")

OLS2<- lm(Car.Purchase.Amount ~ Net.Worth, data = dataset)
summary(OLS2)
plot(Net.Worth,Car.Purchase.Amount,col="red")
abline(OLS2,lwd=3,col="blue")

OLS3<- lm(Car.Purchase.Amount ~ Credit.Card.Debt, data = dataset)
summary(OLS3)
plot(Credit.Card.Debt,Car.Purchase.Amount,col="red")
abline(OLS3,lwd=3,col="blue")

OLS4<- lm(Car.Purchase.Amount ~ Annual.Salary, data = dataset)
summary(OLS4)
plot(Annual.Salary,Car.Purchase.Amount,col="red")
abline(OLS4,lwd=3,col="blue") 

OLS5<- lm(Car.Purchase.Amount ~ gender_factor, data = dataset)
summary(OLS5)
boxplot(Car.Purchase.Amount ~ factor(gender_factor), data = dataset, xlab = "Gender factor", ylab = "Car amount", main = "Boxplot of Car purchase amount by gender factor", names = c("Male", "Female"))

OLS_Multiple<- lm(Car.Purchase.Amount ~ .,data = dataset)
summary(OLS_Multiple)
anova(OLS1,OLS_Multiple)#Test F Parziale
#Per ottenere la lista degli attributi:
attributes(OLS_Multiple)
coef(OLS_Multiple) ## vettore dei coeff. di regressione #
OLS_Multiple$residuals ## vettore dei residui ei del modello
deviance(OLS_Multiple) #devianza dei residui
OLS_Multiple$fitted #valori della variabile risposta stimati dal modello
confint(OLS_Multiple, level = 0.95) #IC al 95%
# Test ANova
anova((OLS_Multiple))
anova(OLS,OLS_Multiple)
AIC(OLS)
AIC(OLS1)
AIC(OLS2)
AIC(OLS3)
AIC(OLS4)
AIC(OLS5)
AIC(OLS_Multiple)

#both-direction stepwise selection
both <- step(OLS, direction='both', scope=formula(OLS_Multiple))
#se metto l'istruzione trace=0 in step non faccio vedere tutti i risultati
both$anova #risultati della backward stepwise selection 
summary(both)
AIC(both)

#Scegliamo il modello ottenuto con la both-stepwise in quanto l'AIC è più basso del modello completo
# Carica il pacchetto necessario
library(lmtest)

# Esegui il test di Durbin-Watson
dwtest(both, alternative=c("two.sided"))
library (car)
vif(both)

library(tseries)
jarque.bera.test(residuals(both)) #Test di Jarque-Bera sui residui

library(lmtest)
bptest(both,studentize = FALSE) #Test di Breush-Pagan
bptest(both,studentize = TRUE) #Test di Koenker

# Verifica dei residui
par(mfrow = c(2, 2))
plot(both)





