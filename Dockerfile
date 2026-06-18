# --- Etapa 1: Build (Construcción) ---
FROM maven:3.9.6-eclipse-temurin-21-alpine AS build
WORKDIR /app

COPY pom.xml .
RUN mvn dependency:go-offline -B

COPY src ./src
RUN mvn clean package -DskipTests

# --- Etapa 2: Runtime (Ejecución) ---
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# 1. Creamos el usuario seguro 'spring'
RUN addgroup -S spring && adduser -S spring -G spring

# 2. Creamos las carpetas de datos y logs internamente
RUN mkdir -p /app/data /app/logs

# 3. Copiamos el archivo JAR generado
COPY --from=build /app/target/*.jar app.jar

# 4. CRUCIAL: Le damos la propiedad de las carpetas al usuario 'spring' 
# para que la base de datos H2 pueda escribir sin dar "Access Denied"
RUN chown -R spring:spring /app/data /app/logs

# 5. Cambiamos al usuario seguro para correr la app
USER spring:spring

EXPOSE 8082 

ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-XX:MaxRAMPercentage=75.0", "-jar", "app.jar"]