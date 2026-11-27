import { useEffect, useRef } from 'react';

const ChatBox = ({ messages, isTyping = false }) => {
  const messagesEndRef = useRef(null);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages, isTyping]);

  return (
    <div className="h-56 overflow-y-auto p-3 mb-4 rounded-[12px] bg-[#07080d] border border-[#eef0f5]/[0.08] space-y-2">
      {messages.map((msg, index) => {
        const isBot = msg.sender === 'bot';
        return (
          <div
            key={index}
            className={`flex items-baseline justify-between gap-3 px-3 py-2 rounded-[8px] text-[13px] leading-5 animate-enter ${
              isBot
                ? 'bg-[#11141c] text-[#eef0f5] border border-[#eef0f5]/[0.06]'
                : 'bg-[#1a1e28] text-[#eef0f5] border border-[#eef0f5]/[0.08]'
            }`}
          >
            <div className="min-w-0">
              <span className="font-mono text-[11px] text-[#7a8296] mr-2">
                {isBot ? 'sys' : 'you'}
              </span>
              <span className={isBot ? 'text-[#eef0f5]' : 'text-[#a3a9b8]'}>
                {msg.text}
              </span>
            </div>
            <span className="font-mono text-[11px] text-[#7a8296] tabular-nums shrink-0">
              {msg.time}
            </span>
          </div>
        );
      })}

      {isTyping && (
        <div className="flex items-center gap-2 px-3 py-2 rounded-[8px] bg-[#11141c] border border-[#eef0f5]/[0.06] text-[13px] text-[#a3a9b8]">
          <span className="font-mono text-[11px] text-[#7a8296]">sys</span>
          <span>Querying catalog</span>
        </div>
      )}

      <div ref={messagesEndRef} />
    </div>
  );
};

export default ChatBox;
