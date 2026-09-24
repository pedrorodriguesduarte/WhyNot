import { app } from "./app";
import { env } from "./config/env";
import { ensureConfig } from "./lib/config";
import { ensureUploadDir } from "./modules/uploads/uploads.routes";

ensureUploadDir();

ensureConfig()
  .then(() => {
    app.listen(env.port, () => {
      console.log(`WHY NOT API em ${env.publicBaseUrl}`);
    });
  })
  .catch((error) => {
    console.error("Não foi possível iniciar a API.", error);
    process.exit(1);
  });
