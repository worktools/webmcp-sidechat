import "./src/style.css";
import { main_$x_, reload_$x_ } from "./js-out/app.main.mjs";

main_$x_();

if (import.meta.hot) {
  import.meta.hot.accept("./js-out/app.main.mjs", (mod) => {
    if (mod?.reload_$x_) mod.reload_$x_();
  });
}
