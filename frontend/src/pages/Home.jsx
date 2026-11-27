import { useState, useEffect } from 'react';
import { v4 as uuidv4 } from 'uuid';
import { Tags, Monitor, Hash, Gamepad2, RotateCcw, Search, SlidersHorizontal } from 'lucide-react';
import DeveloperInfo from '../components/DeveloperInfo';
import ChatBox from '../components/ChatBox';
import FilterSection from '../components/FilterSection';
import RecommendationCard from '../components/RecommendationCard';
import { getGenres, getPlatforms, getTags, getRecommendations } from '../services/api';

const formatTime = () =>
  new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });

const Home = () => {
  const [sessionId] = useState(uuidv4());

  const [genres, setGenres] = useState([]);
  const [platforms, setPlatforms] = useState([]);
  const [allTags, setAllTags] = useState([]);
  const [filtersLoading, setFiltersLoading] = useState(true);

  const [filters, setFilters] = useState({ genres: [], platforms: [], tags: [] });
  const [messages, setMessages] = useState(() => [
    {
      text: 'Select genres, platforms, or tags below to query the catalog',
      sender: 'bot',
      time: formatTime(),
    },
  ]);

  const [recommendations, setRecommendations] = useState([]);
  const [loading, setLoading] = useState(false);
  const [searched, setSearched] = useState(false);

  const totalFilters = filters.genres.length + filters.platforms.length + filters.tags.length;
  const isLocked = totalFilters === 0;

  const appendMessage = (sender, text) => {
    setMessages((prev) => [...prev, { text, sender, time: formatTime() }]);
  };

  useEffect(() => {
    const fetchInitialData = async () => {
      try {
        const [genresData, platformsData, tagsData] = await Promise.all([
          getGenres(),
          getPlatforms(),
          getTags(),
        ]);
        setGenres(genresData.results || []);
        setPlatforms(platformsData.results || []);
        setAllTags(tagsData.results || []);
      } catch (error) {
        console.error('Failed to load filter data', error);
        appendMessage('bot', 'Could not load filter options. Verify the backend is reachable.');
      } finally {
        setFiltersLoading(false);
      }
    };

    fetchInitialData();
  }, []);

  const handleToggleFilter = (type, id, name) => {
    setFilters((prev) => {
      const currentList = prev[type];
      const isSelected = currentList.includes(id);

      const newList = isSelected
        ? currentList.filter((itemId) => itemId !== id)
        : [...currentList, id];

      appendMessage('user', `${isSelected ? 'Removed' : 'Added'} ${name}`);
      return { ...prev, [type]: newList };
    });
  };

  const handleGetRecommendations = async () => {
    if (isLocked || loading) return;

    setLoading(true);
    setSearched(true);
    setRecommendations([]);

    try {
      const data = await getRecommendations(sessionId, filters);
      const results = data.results || [];
      setRecommendations(results);

      if (results.length > 0) {
        appendMessage(
          'bot',
          `Loaded ${results.length} games across ${totalFilters} active filter${totalFilters === 1 ? '' : 's'}`
        );
      } else {
        appendMessage('bot', 'No games matched those filters. Remove a filter and search again.');
      }
    } catch (error) {
      console.error('Error fetching recommendations', error);
      appendMessage('bot', 'Catalog request failed. Try again in a moment.');
    } finally {
      setLoading(false);
    }
  };

  const handleReset = () => {
    setFilters({ genres: [], platforms: [], tags: [] });
    setRecommendations([]);
    setSearched(false);
    appendMessage('bot', 'Filters cleared');
  };

  return (
    <div className="min-h-screen flex flex-col">
      {/* Quiet Top Bar */}
      <header className="h-14 border-b border-[#eef0f5]/[0.08] bg-[#0b0d14]">
        <div className="max-w-[1440px] h-full mx-auto px-4 sm:px-6 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="w-8 h-8 rounded-[8px] bg-[#11141c] border border-[#eef0f5]/[0.08] flex items-center justify-center text-[#eef0f5]">
              <Gamepad2 size={18} strokeWidth={1.5} />
            </div>
            <span className="text-base font-semibold tracking-tight text-[#eef0f5]">
              GameGuru
            </span>
            <span className="hidden sm:inline-flex items-center gap-1.5 text-xs text-[#7a8296] ml-2 pl-3 border-l border-[#eef0f5]/[0.08]">
              <span className="w-1.5 h-1.5 rounded-full bg-[#4cc38a]" />
              RAWG catalog
            </span>
          </div>

          <DeveloperInfo />
        </div>
      </header>

      {/* Main App Shell */}
      <main className="flex-1 max-w-[1440px] w-full mx-auto px-4 sm:px-6 py-6">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
          {/* Left Rail: Preference Log & Filters */}
          <aside className="lg:col-span-4 bg-[#11141c] rounded-[16px] border border-[#eef0f5]/[0.08] p-4 sm:p-5">
            <div className="flex items-center justify-between mb-4 pb-3 border-b border-[#eef0f5]/[0.08]">
              <div>
                <h1 className="text-base font-medium text-[#eef0f5]">Game finder</h1>
                <p className="text-xs text-[#7a8296] mt-0.5">
                  Combine genres, platforms, and tags
                </p>
              </div>
              <span className="font-mono text-xs text-[#a3a9b8] tabular-nums">
                {totalFilters} selected
              </span>
            </div>

            <ChatBox messages={messages} isTyping={loading} />

            <FilterSection
              title="Genres"
              icon={Tags}
              options={genres}
              selectedIds={filters.genres}
              onToggle={handleToggleFilter}
              type="genres"
              loading={filtersLoading}
            />

            <FilterSection
              title="Platforms"
              icon={Monitor}
              options={platforms}
              selectedIds={filters.platforms}
              onToggle={handleToggleFilter}
              type="platforms"
              loading={filtersLoading}
            />

            <FilterSection
              title="Tags"
              icon={Hash}
              options={allTags}
              selectedIds={filters.tags}
              onToggle={handleToggleFilter}
              type="tags"
              loading={filtersLoading}
            />

            {/* Primary & Secondary Actions */}
            <div className="flex gap-2 pt-3 mt-4 border-t border-[#eef0f5]/[0.08]">
              <button
                type="button"
                onClick={handleGetRecommendations}
                disabled={isLocked || loading}
                className={`flex-1 h-10 px-4 rounded-[8px] text-sm font-medium flex items-center justify-center gap-2 transition-[background-color,color,transform] duration-150 active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#3b82f6]/60 ${
                  isLocked || loading
                    ? 'bg-[#1a1e28] text-[#7a8296] border border-[#eef0f5]/[0.06] cursor-not-allowed'
                    : 'bg-[#eef0f5] text-[#0b0d14] hover:bg-white cursor-pointer'
                }`}
              >
                <Search size={16} strokeWidth={1.5} />
                <span>{loading ? 'Searching' : 'Get recommendations'}</span>
              </button>

              <button
                type="button"
                onClick={handleReset}
                disabled={isLocked && !searched}
                className={`h-10 px-3.5 rounded-[8px] text-sm font-medium flex items-center justify-center gap-1.5 border transition-[background-color,color,transform] duration-150 active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#3b82f6]/60 ${
                  isLocked && !searched
                    ? 'bg-[#11141c] text-[#7a8296]/50 border-[#eef0f5]/[0.06] cursor-not-allowed'
                    : 'bg-[#1a1e28] text-[#a3a9b8] border-[#eef0f5]/[0.08] hover:text-[#eef0f5] hover:bg-[#222734] cursor-pointer'
                }`}
              >
                <RotateCcw size={16} strokeWidth={1.5} />
                <span>Reset</span>
              </button>
            </div>
          </aside>

          {/* Right Workspace: Game Catalog Results */}
          <section className="lg:col-span-8 min-w-0">
            <div className="flex items-baseline justify-between mb-4 pb-3 border-b border-[#eef0f5]/[0.08]">
              <div>
                <h2 className="text-[28px] leading-[1.15] tracking-[-0.02em] font-medium text-[#eef0f5]">
                  Recommendations
                </h2>
                <p className="text-sm text-[#a3a9b8] mt-1">
                  Top-rated titles ordered by community rating
                </p>
              </div>
              <span className="font-mono text-xs text-[#7a8296] tabular-nums">
                {recommendations.length} results
              </span>
            </div>

            {loading ? (
              <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
                {Array.from({ length: 6 }).map((_, idx) => (
                  <div
                    key={idx}
                    className="bg-[#11141c] border border-[#eef0f5]/[0.08] rounded-[12px] overflow-hidden h-80 flex flex-col"
                  >
                    <div className="h-44 skeleton-surface" />
                    <div className="p-4 space-y-3 flex-1">
                      <div className="h-4 w-3/4 rounded-[6px] skeleton-surface" />
                      <div className="h-3 w-1/2 rounded-[6px] skeleton-surface" />
                      <div className="h-12 w-full rounded-[6px] skeleton-surface" />
                    </div>
                  </div>
                ))}
              </div>
            ) : recommendations.length > 0 ? (
              <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
                {recommendations.map((game, idx) => (
                  <RecommendationCard key={game.id} game={game} index={idx} />
                ))}
              </div>
            ) : (
              <div className="flex flex-col items-center justify-center py-20 px-6 text-center bg-[#11141c] rounded-[16px] border border-[#eef0f5]/[0.08] min-h-96">
                <div className="w-10 h-10 rounded-[10px] bg-[#1a1e28] border border-[#eef0f5]/[0.08] flex items-center justify-center mb-4 text-[#7a8296]">
                  {searched ? (
                    <Search size={18} strokeWidth={1.5} />
                  ) : (
                    <SlidersHorizontal size={18} strokeWidth={1.5} />
                  )}
                </div>
                <h3 className="text-base font-medium text-[#eef0f5] mb-1">
                  {searched ? 'No matching titles' : 'No filters selected'}
                </h3>
                <p className="text-sm text-[#a3a9b8] max-w-sm">
                  {searched
                    ? 'Remove one or more filters on the left and run the search again.'
                    : 'Choose at least one genre, platform, or tag on the left to load recommendations.'}
                </p>
              </div>
            )}
          </section>
        </div>
      </main>
    </div>
  );
};

export default Home;
