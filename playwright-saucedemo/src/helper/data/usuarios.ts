/**
 * Datos de prueba centralizados.
 * Las credenciales son públicas y las provee el propio Sauce Demo / el enunciado del reto.
 */
export const PASSWORD = 'secret_sauce';

export const USUARIOS: Record<string, { username: string; password: string }> = {
  standard_user: { username: 'standard_user', password: PASSWORD },
  locked_out_user: { username: 'locked_out_user', password: PASSWORD },
};
