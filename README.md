# World Beauty: Instant Prime Perú

Página para captar distribuidoras de Instant Prime en Perú y para comprar por WhatsApp.

- `index.html`: la página completa. El WhatsApp y los precios de los packs están en `CONFIG`, al final del archivo; los precios también aparecen en la sección `packs`, y el número en los enlaces `wa.me`.
- `assets/`: video, imágenes y tipografías.

Para verla en tu computadora: `npx serve .`

## Publicación

- GitHub Pages: https://thomasgarrid0.github.io/world-beauty/ (se actualiza con cada push a `main`).
- Cloudflare Pages: https://instant-prime-peru.pages.dev/ (no se actualiza sola). Para subir cambios:

  ```
  bash cloudflare-build.sh && npx wrangler pages deploy dist-cloudflare --project-name instant-prime-peru --branch main
  ```

  Si cambias el video, borra antes la carpeta `dist-cloudflare/assets/video/hls`.
