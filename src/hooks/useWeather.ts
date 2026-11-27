import { useEffect, useState, useCallback } from 'react';

export interface WeatherData {
  temp: number;
  weatherCode: number;
  isDay: boolean;
  wind: number;
  humidity: number;
  description: string;
  city?: string;
}

const CODE_MAP: Record<number, string> = {
  0: 'Clear',
  1: 'Mainly clear',
  2: 'Partly cloudy',
  3: 'Overcast',
  45: 'Fog',
  48: 'Rime fog',
  51: 'Light drizzle',
  61: 'Rain',
  63: 'Rain',
  65: 'Heavy rain',
  71: 'Snow',
  80: 'Showers',
  95: 'Thunderstorm',
};

export interface WeatherSettings {
  enabled: boolean;
  useGeo: boolean;
  lat: number;
  lon: number;
  manualNight: boolean | null; // null = auto from API / clock
}

const DEFAULT: WeatherSettings = {
  enabled: false,
  useGeo: true,
  lat: 55.75,
  lon: 37.62,
  manualNight: null,
};

export function useWeather(settings: WeatherSettings) {
  const [data, setData] = useState<WeatherData | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchWeather = useCallback(async () => {
    if (!settings.enabled) {
      setData(null);
      return;
    }
    setLoading(true);
    setError(null);
    try {
      let lat = settings.lat;
      let lon = settings.lon;

      if (settings.useGeo && navigator.geolocation) {
        try {
          const pos = await new Promise<GeolocationPosition>((res, rej) =>
            navigator.geolocation.getCurrentPosition(res, rej, { timeout: 5000 })
          );
          lat = pos.coords.latitude;
          lon = pos.coords.longitude;
        } catch {
          /* keep defaults */
        }
      }

      const url =
        `https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lon}` +
        `&current=temperature_2m,relative_humidity_2m,weather_code,is_day,wind_speed_10m`;

      const res = await fetch(url);
      const json = await res.json();
      const c = json.current;
      const code = c.weather_code as number;
      setData({
        temp: c.temperature_2m,
        weatherCode: code,
        isDay: settings.manualNight === null ? !!c.is_day : !settings.manualNight,
        wind: c.wind_speed_10m,
        humidity: c.relative_humidity_2m,
        description: CODE_MAP[code] || CODE_MAP[Math.floor(code / 10) * 10] || 'Unknown',
      });
    } catch (e) {
      setError('Weather unavailable');
      // Fallback: time-based day/night
      const hour = new Date().getHours();
      const isDay = settings.manualNight === null ? hour >= 6 && hour < 20 : !settings.manualNight;
      setData({
        temp: 0,
        weatherCode: 0,
        isDay,
        wind: 0,
        humidity: 50,
        description: isDay ? 'Day' : 'Night',
      });
    } finally {
      setLoading(false);
    }
  }, [settings]);

  useEffect(() => {
    fetchWeather();
    if (!settings.enabled) return;
    const t = setInterval(fetchWeather, 15 * 60 * 1000);
    return () => clearInterval(t);
  }, [fetchWeather, settings.enabled]);

  return { data, loading, error, refresh: fetchWeather };
}

export { DEFAULT as defaultWeatherSettings };
