//! Issue #716: a dead player standing in a nether portal still gets a working Respawn button.
use super::super::{boxed, App};
use crate::args::Args;
use gui::screens::{Death, Effect, Event};
use world::chunk::Chunk;

/// `onDeathUpdate` calls `setDead()` at `deathTime == 20` and `World.updateEntities` skips the player
/// from then on, so the portal stops closing `GuiGameOver` and its `enableButtonsTimer` can reach 20.
#[test]
fn respawn_button_enables_for_a_dead_player_in_a_portal() {
    let mut app = App::new(Args {
        username: "Ferro".into(),
        auth: None,
        assets_dir: None,
        server: None,
        game_dir: std::env::temp_dir().join("ferrocraft-no-such-game-dir"),
        ..Default::default()
    });
    app.ui.in_world = true;
    app.game.player = Some(world::Player::new([0.5, 64.0, 0.5], 0.0));
    let mut c = Chunk::new(0, 0);
    c.set_block(0, 64, 0, 90 << 4);
    app.game.store.insert(c);
    app.game.health = 0.0;
    app.ui.dead = Some(0);
    let m = metrics!(app);
    app.ui.open(&m, boxed(Death::new(0)));

    let (x, y) = (app.ui.width / 2, app.ui.height / 4 + 82);
    let click = Event::Click { x, y, button: 0 };
    for _ in 0..20 {
        app.tick_once();
    }
    let m = metrics!(app);
    let early = app.ui.event(&m, click, false);
    assert!(!early.iter().any(|e| matches!(e, Effect::Respawn)));

    for _ in 0..40 {
        app.tick_once();
    }
    assert!(app.ui.is_game_over());
    let m = metrics!(app);
    let late = app.ui.event(&m, click, false);
    assert!(late.iter().any(|e| matches!(e, Effect::Respawn)));
}
