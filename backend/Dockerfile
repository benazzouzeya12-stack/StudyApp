FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY global.json ./
COPY StudyApi/StudyApi.csproj StudyApi/
RUN dotnet restore StudyApi/StudyApi.csproj
COPY StudyApi/ StudyApi/
RUN dotnet publish StudyApi/StudyApi.csproj -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
ENV ASPNETCORE_URLS=http://+:8080
ENTRYPOINT ["dotnet", "StudyApi.dll"]
