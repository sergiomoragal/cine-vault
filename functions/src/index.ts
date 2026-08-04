/**
 * Notificaciones de estrenos (Movie App).
 *
 * Una función programada consulta los próximos estrenos de TMDB y envía una
 * notificación FCM al topic `upcoming_releases`, al que se suscriben los
 * usuarios de la app.
 *
 * Requiere la variable de entorno TMDB_API_KEY al desplegar:
 *   firebase functions:config:set tmdb.apikey="TU_CLAVE"
 *   (o usa process.env.TMDB_API_KEY con --set-env-vars en la CLI)
 */

import * as admin from 'firebase-admin';
import { getMessaging } from 'firebase-admin/messaging';
import * as logger from 'firebase-functions/logger';
import { onSchedule } from 'firebase-functions/v2/scheduler';

admin.initializeApp();

const TMDB_API_KEY =
  process.env.TMDB_API_KEY ??
  (admin.apps[0]?.options as { apiKey?: string } | undefined)?.apiKey ??
  '';

const TOPIC = 'upcoming_releases';
const WINDOW_DAYS = 7;
const TMDB_UPCOMING_URL =
  'https://api.themoviedb.org/3/movie/upcoming?language=es-ES&page=1';

interface TmdbMovie {
  id: number;
  title: string;
  release_date?: string;
}

function parseDate(iso: string): Date | null {
  const d = new Date(`${iso}T00:00:00`);
  return Number.isNaN(d.getTime()) ? null : d;
}

export const notifyUpcomingPremieres = onSchedule(
  { schedule: 'every 6 hours', timeZone: 'Europe/Madrid' },
  async () => {
    if (!TMDB_API_KEY) {
      logger.warn('TMDB_API_KEY no configurada. Función abortada.');
      return;
    }

    let movies: TmdbMovie[];
    try {
      const response = await fetch(TMDB_UPCOMING_URL, {
        headers: {
          Authorization: `Bearer ${TMDB_API_KEY}`,
          accept: 'application/json',
        },
      });
      if (!response.ok) {
        logger.error('Error de TMDB', response.status);
        return;
      }
      const data = (await response.json()) as { results: TmdbMovie[] };
      movies = data.results ?? [];
    } catch (error) {
      logger.error('No se pudo consultar TMDB', error);
      return;
    }

    const now = new Date();
    const limit = new Date(now.getTime() + WINDOW_DAYS * 24 * 60 * 60 * 1000);

    const upcoming = movies
      .filter((m) => {
        if (!m.release_date) return false;
        const date = parseDate(m.release_date);
        return date !== null && date >= now && date <= limit;
      })
      .slice(0, 3);

    if (upcoming.length === 0) {
      logger.info('No hay estrenos en los próximos días.');
      return;
    }

    const titles = upcoming.map((m) => m.title).join(', ');

    await getMessaging().send({
      notification: {
        title: '🎬 Nuevos estrenos',
        body: titles,
      },
      topic: TOPIC,
    });

    logger.info('Notificación de estrenos enviada', { titles });
  },
);
