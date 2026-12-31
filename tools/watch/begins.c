// For `begins.py`: how well a piece of Roblox's own concrete or slate agrees with a picture of it, for each place where it may begin.
// A bin is a small square of the piece with its grain `g`, and a cell is 4 x 4 of them, so small that it lies in one band or two.
#include <math.h>
#include <stdlib.h>
#include <string.h>
#define TILE 128
typedef struct {
  const float *tile, *dice; // the material's picture, TILE dots wide, and the 32 x 32 dice
  int bins, cells;
  const float *u, *v, *g, *w; // each bin's middle, its grain, and how much it counts
  const int *cell;
  const float *cu, *cv; // each cell's middle
} Piece;

static float band(const float *dice, float x, float y) {
  x = x * 0.96f - 0.5f, y = y * 0.96f - 0.5f;
  float a = floorf(x), b = floorf(y), fx = x - a, fy = y - b;
  int i = (int)a & 31, j = (int)b & 31, i1 = (i + 1) & 31, j1 = (j + 1) & 31;
  return 8 * ((dice[j * 32 + i] * (1 - fx) + dice[j * 32 + i1] * fx) * (1 - fy) + (dice[j1 * 32 + i] * (1 - fx) + dice[j1 * 32 + i1] * fx) * fy);
}

// For each cell and each of the nine shifts: the grain times the picture, the picture squared, and two neighbors multiplied.
static void sums(const Piece *p, float x, float y, float *with, float *own, float *next) {
  memset(with, 0, 27 * p->cells * sizeof(float));
  int ox[9], oy[9];
  for (int i = 0; i < 9; i++) ox[i] = (int)floorf((x + sinf(3.f * i) + 8) * TILE), oy[i] = (int)floorf((y + sinf(7.f * i) + 8) * TILE);
  for (int b = 0; b < p->bins; b++) {
    int at = (int)floorf(p->u[b] * TILE), down = (int)floorf(p->v[b] * TILE), c = p->cell[b];
    float t[9];
    for (int i = 0; i < 9; i++) t[i] = p->tile[((down + oy[i]) & (TILE - 1)) * TILE + ((at + ox[i]) & (TILE - 1))];
    for (int i = 0; i < 9; i++) {
      with[i * p->cells + c] += p->w[b] * p->g[b] * t[i];
      own[i * p->cells + c] += p->w[b] * t[i] * t[i];
      if (i < 8) next[i * p->cells + c] += p->w[b] * t[i] * t[i + 1];
    }
  }
}

static double agree(const Piece *p, float x, float y, const float *with, const float *own, const float *next) {
  double n = 0, d = 0;
  for (int c = 0; c < p->cells; c++) {
    float l = band(p->dice, p->cu[c] + x, p->cv[c] + y);
    int i = l < 7 ? (int)l : 7, a = i * p->cells + c, b = a + p->cells;
    float f = l - i, h = 1 - f;
    n += h * with[a] + f * with[b];
    d += h * h * own[a] + f * f * own[b] + 2 * f * h * next[a];
  }
  return n > 0 ? n * n / (d + 1e-9) : 0;
}

// `many` places within one tile. With `whole`, each is tried in all 100 x 100 tiles, after which the bands come again: the best, its
// two whole numbers, and the second best.
void begins(const Piece *p, int many, const float *at, int whole, float *out) {
#pragma omp parallel
  {
    float *with = malloc(27 * p->cells * sizeof(float)), *own = with + 9 * p->cells, *next = own + 9 * p->cells;
#pragma omp for schedule(dynamic, 1)
    for (int k = 0; k < many; k++) {
      float x = at[2 * k], y = at[2 * k + 1], *o = out + 4 * k;
      sums(p, x, y, with, own, next);
      memset(o, 0, 4 * sizeof(float));
      for (int j = 0; j < (whole ? 100 : 1); j++)
        for (int i = 0; i < (whole ? 100 : 1); i++) {
          float s = agree(p, x + i, y + j, with, own, next);
          if (s > o[0]) o[3] = o[0], o[0] = s, o[1] = i, o[2] = j;
          else if (s > o[3]) o[3] = s;
        }
    }
    free(with);
  }
}
