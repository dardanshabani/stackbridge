const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content");
const liveSocket = new window.LiveView.LiveSocket("/live", window.Phoenix.Socket, {params: {_csrf_token: csrfToken}});
liveSocket.connect();
window.liveSocket = liveSocket;

window.addEventListener("phx:focus-goal", () => {
  requestAnimationFrame(() => {
    const goal = document.getElementById("goal");
    if (goal) {
      goal.scrollIntoView({behavior: "smooth", block: "center"});
      goal.focus({preventScroll: true});
    }
  });
});
