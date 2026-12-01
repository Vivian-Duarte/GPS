
import requests


def consultar_previsao(latitude, longitude):
    url = "https://api.open-meteo.com/v1/forecast"

    parametros = {
        "latitude": latitude,
        "longitude": longitude,
        "current": (
            "temperature_2m,"
            "relative_humidity_2m,"
            "precipitation,"
            "weather_code,"
            "wind_speed_10m"
        ),
        "hourly": (
            "temperature_2m,"
            "precipitation_probability,"
            "precipitation,"
            "weather_code,"
            "wind_speed_10m"
        ),
        "forecast_days": 7,
        "timezone": "auto",
    }

    resposta = requests.get(
        url,
        params=parametros,
        timeout=15
    )

    resposta.raise_for_status()

    return resposta.json()