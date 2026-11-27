import { Star, ArrowUpRight } from 'lucide-react';

const RecommendationCard = ({ game, index = 0 }) => {
  const imageUrl = game.background_image || 'https://via.placeholder.com/400x225?text=No+Image';
  const releaseYear = game.released ? new Date(game.released).getFullYear() : 'TBA';
  const rating = game.rating ? game.rating.toFixed(1) : '—';
  const tags = game.tags ? game.tags.slice(0, 3).map((tag) => tag.name) : [];
  const cleanDescription =
    (game.description || '').replace(/<[^>]*>?/gm, '').trim() || 'No description available.';
  const staggerMs = Math.min(index, 5) * 45;

  return (
    <article
      style={{ animationDelay: `${staggerMs}ms` }}
      className="animate-enter bg-[#11141c] rounded-[12px] overflow-hidden border border-[#eef0f5]/[0.08] hover:bg-[#151923] hover:border-[#eef0f5]/[0.16] transition-colors duration-150 cursor-pointer group flex flex-col h-full"
      onClick={() => window.open(game.website || `https://rawg.io/games/${game.slug}`, '_blank')}
    >
      <div className="h-44 relative overflow-hidden shrink-0 bg-[#07080d]">
        <img
          src={imageUrl}
          alt={`${game.name} cover art`}
          loading="lazy"
          className="w-full h-full object-cover"
        />
        <div
          className="absolute inset-0 pointer-events-none"
          style={{
            background:
              'linear-gradient(to top, #11141c 0%, rgba(17, 20, 28, 0.35) 38%, rgba(17, 20, 28, 0) 70%)',
          }}
        />

        <div className="absolute top-3 left-3 right-3 flex items-center justify-between gap-2">
          {game.metacritic ? (
            <span
              className={`px-2 py-0.5 rounded-[6px] font-mono text-xs font-medium tabular-nums bg-[#0b0d14]/85 border border-[#eef0f5]/10 ${
                game.metacritic >= 75 ? 'text-[#4cc38a]' : 'text-[#eef0f5]'
              }`}
            >
              MC {game.metacritic}
            </span>
          ) : (
            <span />
          )}

          <span className="px-2 py-0.5 rounded-[6px] font-mono text-xs font-medium tabular-nums bg-[#0b0d14]/85 border border-[#eef0f5]/10 text-[#eef0f5] flex items-center gap-1">
            <Star size={12} strokeWidth={1.5} className="text-[#f59e0b]" fill="currentColor" />
            {rating}
          </span>
        </div>
      </div>

      <div className="p-4 sm:p-5 flex flex-col flex-1">
        <div className="flex items-start justify-between gap-2 mb-1">
          <h3 className="text-base font-medium text-[#eef0f5] line-clamp-1">
            {game.name}
          </h3>
          <ArrowUpRight
            size={16}
            strokeWidth={1.5}
            className="text-[#7a8296] group-hover:text-[#eef0f5] shrink-0 mt-0.5 transition-colors duration-150"
          />
        </div>

        <div className="flex items-center gap-2 mb-3 font-mono text-xs text-[#7a8296] tabular-nums">
          <span>{releaseYear}</span>
          {game.genres && game.genres.length > 0 && (
            <>
              <span>·</span>
              <span className="font-sans text-[#a3a9b8] truncate">{game.genres[0].name}</span>
            </>
          )}
        </div>

        <p className="text-[13px] text-[#a3a9b8] mb-4 line-clamp-3 leading-5 flex-1">
          {cleanDescription}
        </p>

        {tags.length > 0 && (
          <div className="flex flex-wrap gap-1.5 mt-auto pt-3 border-t border-[#eef0f5]/[0.06]">
            {tags.map((tag, idx) => (
              <span
                key={idx}
                className="bg-[#1a1e28] border border-[#eef0f5]/[0.06] px-2 py-0.5 rounded-[6px] text-xs text-[#a3a9b8]"
              >
                {tag}
              </span>
            ))}
          </div>
        )}
      </div>
    </article>
  );
};

export default RecommendationCard;
