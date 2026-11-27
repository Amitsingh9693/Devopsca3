import { useState, useRef, useEffect } from 'react';
import { ChevronDown, Code, Bug, Lightbulb, ExternalLink } from 'lucide-react';

const DeveloperInfo = () => {
  const [isOpen, setIsOpen] = useState(false);
  const dropdownRef = useRef(null);

  useEffect(() => {
    const handleClickOutside = (event) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
        setIsOpen(false);
      }
    };
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  return (
    <div className="relative z-40" ref={dropdownRef}>
      <button
        type="button"
        onClick={() => setIsOpen(!isOpen)}
        aria-expanded={isOpen}
        className="h-9 flex items-center gap-2 px-3 rounded-[8px] bg-[#11141c] border border-[#eef0f5]/[0.08] text-sm font-medium text-[#a3a9b8] hover:bg-[#1a1e28] hover:text-[#eef0f5] active:scale-[0.98] transition-[background-color,color,transform] duration-150 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#3b82f6]/60 cursor-pointer"
      >
        <span className="w-5 h-5 rounded-[4px] bg-[#1a1e28] border border-[#eef0f5]/[0.08] flex items-center justify-center font-mono text-[11px] font-medium text-[#eef0f5]">
          AK
        </span>
        <span className="hidden sm:inline">Development team</span>
        <ChevronDown
          size={16}
          strokeWidth={1.5}
          className={`text-[#7a8296] transition-transform duration-150 ${isOpen ? 'rotate-180' : ''}`}
        />
      </button>

      {isOpen && (
        <div className="absolute right-0 mt-2 w-64 bg-[#11141c] border border-[#eef0f5]/[0.08] rounded-[12px] shadow-[0_12px_32px_rgba(0,0,0,0.45)] p-2 animate-menu z-50">
          <div className="px-2 py-2 border-b border-[#eef0f5]/[0.08] mb-1">
            <div className="text-xs text-[#7a8296] mb-2">Maintainer</div>
            <div className="flex items-center gap-2.5 px-2 py-1.5 rounded-[8px] bg-[#1a1e28]">
              <div className="w-7 h-7 rounded-[6px] bg-[#0b0d14] border border-[#eef0f5]/[0.08] text-[#eef0f5] flex items-center justify-center font-mono text-xs font-medium">
                AK
              </div>
              <div>
                <div className="text-sm font-medium text-[#eef0f5]">Amit Kumar</div>
                <div className="text-xs text-[#7a8296]">DevOps and full-stack</div>
              </div>
            </div>
          </div>

          <a
            href="https://github.com/Amitsingh9693/Devopsca3"
            target="_blank"
            rel="noreferrer"
            className="flex items-center justify-between px-2.5 py-2 rounded-[8px] text-sm text-[#a3a9b8] hover:bg-[#1a1e28] hover:text-[#eef0f5] transition-colors duration-150"
          >
            <span className="flex items-center gap-2.5">
              <Code size={16} strokeWidth={1.5} className="text-[#7a8296]" />
              Source repository
            </span>
            <ExternalLink size={14} strokeWidth={1.5} className="text-[#7a8296]" />
          </a>

          <a
            href="https://github.com/Amitsingh9693/Devopsca3/issues"
            target="_blank"
            rel="noreferrer"
            className="flex items-center justify-between px-2.5 py-2 rounded-[8px] text-sm text-[#a3a9b8] hover:bg-[#1a1e28] hover:text-[#eef0f5] transition-colors duration-150"
          >
            <span className="flex items-center gap-2.5">
              <Bug size={16} strokeWidth={1.5} className="text-[#7a8296]" />
              Report an issue
            </span>
            <ExternalLink size={14} strokeWidth={1.5} className="text-[#7a8296]" />
          </a>

          <a
            href="https://github.com/Amitsingh9693/Devopsca3/issues"
            target="_blank"
            rel="noreferrer"
            className="flex items-center justify-between px-2.5 py-2 rounded-[8px] text-sm text-[#a3a9b8] hover:bg-[#1a1e28] hover:text-[#eef0f5] transition-colors duration-150"
          >
            <span className="flex items-center gap-2.5">
              <Lightbulb size={16} strokeWidth={1.5} className="text-[#7a8296]" />
              Request a feature
            </span>
            <ExternalLink size={14} strokeWidth={1.5} className="text-[#7a8296]" />
          </a>
        </div>
      )}
    </div>
  );
};

export default DeveloperInfo;
