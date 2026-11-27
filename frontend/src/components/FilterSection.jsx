import { useState } from 'react';
import { ChevronDown } from 'lucide-react';

const FilterSection = ({ title, icon: Icon, options, selectedIds, onToggle, type, loading = false }) => {
  const [expanded, setExpanded] = useState(type === 'genres');
  const selectedCount = selectedIds.length;
  const visibleLimit = 12;
  const hasMore = options.length > visibleLimit;
  const displayedOptions = expanded || !hasMore ? options : options.slice(0, visibleLimit);

  return (
    <div className="bg-[#11141c] rounded-[12px] p-4 mb-3 border border-[#eef0f5]/[0.08]">
      <div className="flex items-center justify-between mb-3">
        <div className="flex items-center gap-2">
          <span className="w-4 h-4 flex items-center justify-center text-[#7a8296]">
            <Icon size={16} strokeWidth={1.5} />
          </span>
          <h3 className="text-sm font-medium text-[#eef0f5]">{title}</h3>
        </div>

        <div className="flex items-center gap-3">
          {selectedCount > 0 && (
            <span className="font-mono text-xs text-[#60a5fa] tabular-nums">
              {selectedCount} active
            </span>
          )}
          {hasMore && (
            <button
              type="button"
              onClick={() => setExpanded(!expanded)}
              className="text-xs text-[#7a8296] hover:text-[#eef0f5] flex items-center gap-1 transition-colors duration-150 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#3b82f6]/60 rounded-[4px] cursor-pointer"
            >
              <span>{expanded ? 'Less' : `+${options.length - visibleLimit}`}</span>
              <ChevronDown
                size={14}
                strokeWidth={1.5}
                className={`transition-transform duration-150 ${expanded ? 'rotate-180' : ''}`}
              />
            </button>
          )}
        </div>
      </div>

      <div className="flex flex-wrap gap-2">
        {loading ? (
          Array.from({ length: 8 }).map((_, idx) => (
            <div
              key={idx}
              className="h-8 rounded-[8px] skeleton-surface"
              style={{ width: `${64 + (idx % 4) * 16}px` }}
            />
          ))
        ) : (
          displayedOptions.map((option) => {
            const isActive = selectedIds.includes(option.id);
            return (
              <button
                type="button"
                key={option.id}
                onClick={() => onToggle(type, option.id, option.name)}
                aria-pressed={isActive}
                className={`h-8 px-3 rounded-[8px] text-[13px] border select-none flex items-center gap-1.5 transition-[background-color,border-color,color,transform] duration-150 active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#3b82f6]/60 cursor-pointer ${
                  isActive
                    ? 'bg-[#2563eb] text-[#eef0f5] border-[#3b82f6] font-medium shadow-[inset_0_1px_0_rgba(255,255,255,0.16)]'
                    : 'bg-[#1a1e28] text-[#a3a9b8] border-[#eef0f5]/[0.08] hover:bg-[#222734] hover:text-[#eef0f5]'
                }`}
                title={option.name}
              >
                {option.name}
              </button>
            );
          })
        )}

        {!loading && options.length === 0 && (
          <div className="text-xs text-[#7a8296] py-1">No {title.toLowerCase()} loaded</div>
        )}
      </div>
    </div>
  );
};

export default FilterSection;
