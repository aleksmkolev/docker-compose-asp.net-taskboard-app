# Multi-stage Dockerfile for TaskBoard ASP.NET Core 6.0 app

# Base runtime image
FROM mcr.microsoft.com/dotnet/aspnet:6.0 AS base
WORKDIR /app
# Use a non-privileged port inside the container
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080

# Build image
FROM mcr.microsoft.com/dotnet/sdk:6.0 AS build
WORKDIR /src

# Copy solution and project files first to leverage Docker layer caching for restore
COPY ["TaskBoard.sln", "."]
COPY ["TaskBoard.WebApp/TaskBoard.WebApp.csproj", "TaskBoard.WebApp/"]
COPY ["TaskBoard.Data/TaskBoard.Data.csproj", "TaskBoard.Data/"]

# Restore dependencies
RUN dotnet restore "TaskBoard.WebApp/TaskBoard.WebApp.csproj"

# Copy the rest of the source
COPY . .

# Build
WORKDIR /src/TaskBoard.WebApp
RUN dotnet build "TaskBoard.WebApp.csproj" -c Release -o /app/build

# Publish
FROM build AS publish
RUN dotnet publish "TaskBoard.WebApp.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Final runtime image
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "TaskBoard.WebApp.dll"]

