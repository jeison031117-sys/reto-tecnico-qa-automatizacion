import * as dotenv from 'dotenv';

/** Carga las variables del ambiente indicado en ENV (dev | uat). */
export const loadEnv = (): void => {
  const env = process.env.ENV || 'dev';
  dotenv.config({ path: `src/helper/env/.env.${env}`, override: true, quiet: true });
  if (!process.env.BASEURL) {
    throw new Error(`No se encontró BASEURL para el ambiente "${env}"`);
  }
};
