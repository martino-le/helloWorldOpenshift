# Build stage (match 8.0 / 9.0 / 10.0 to your TargetFramework)
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Copy project file and restore dependencies
COPY helloWorld/helloWorld.csproj helloWorld/
RUN dotnet restore helloWorld/helloWorld.csproj

# Copy the rest of the source and publish
COPY . .
RUN dotnet publish helloWorld/helloWorld.csproj -c Release -o /app/publish --no-restore

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app
COPY --from=build /app/publish .

# OpenShift runs containers with a random non-root UID on port 8080
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
USER 1001

ENTRYPOINT ["dotnet", "helloWorld.dll"]