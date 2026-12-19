# ==============================================================================
# Stage 1: Build (Компиляция и сборка артефакта)
# ==============================================================================
FROM maven:3.9.6-eclipse-temurin-21-alpine AS builder

WORKDIR /build

# Кэширование Maven-зависимостей
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Копирование исходников и сборка JAR
COPY src ./src
RUN mvn -DskipTests package

# ==============================================================================
# Stage 2: Runtime (Запуск приложения)
# ==============================================================================
FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Копирование артефакта из этапа builder с установкой прав
COPY --from=builder /build/target/Personal_finance-1.0-SNAPSHOT.jar ./Personal_finance-1.0-SNAPSHOT.jar

EXPOSE 8080

# Использование Exec-формы для корректного PID 1
ENTRYPOINT ["java", "-jar", "Personal_finance-1.0-SNAPSHOT.jar"]